-- PMO Resource Management schema (multi-tenant, RLS)
-- Applied to Supabase as migration `pmo_resource_schema` on 2026-07-09.
-- Data tables use text PKs: the client generates ids (crypto.randomUUID),
-- and legacy local data may carry non-uuid ids from the localStorage era.

create type raid_type as enum ('Risk','Assumption','Issue','Dependency');

create table organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  std_week numeric not null default 40,
  warn_pct numeric not null default 0.9,
  created_at timestamptz not null default now()
);

create table org_members (
  org_id uuid not null references organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('admin','member')),
  created_at timestamptz not null default now(),
  primary key (org_id, user_id)
);

create table invites (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references organizations(id) on delete cascade,
  email text not null,
  role text not null default 'member' check (role in ('admin','member')),
  invited_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  accepted_at timestamptz
);

create table people (
  id text primary key,
  org_id uuid not null references organizations(id) on delete cascade,
  name text not null,
  role text,
  team text,
  skills jsonb not null default '[]',
  capacity_hours numeric not null default 40,
  updated_at timestamptz not null default now()
);

create table projects (
  id text primary key,
  org_id uuid not null references organizations(id) on delete cascade,
  name text not null,
  status text,
  color text,
  scope text,
  updated_at timestamptz not null default now()
);

create table status_updates (
  id text primary key,
  org_id uuid not null references organizations(id) on delete cascade,
  project_id text not null references projects(id) on delete cascade,
  date date,
  status text,
  text text,
  updated_at timestamptz not null default now()
);

create table raid_items (
  id text primary key,
  org_id uuid not null references organizations(id) on delete cascade,
  project_id text not null references projects(id) on delete cascade,
  type raid_type not null,
  title text not null,
  detail text,
  owner text,
  severity text,
  status text,
  due date,
  updated_at timestamptz not null default now()
);

create table allocations (
  id text primary key,
  org_id uuid not null references organizations(id) on delete cascade,
  person_id text not null references people(id) on delete cascade,
  project_id text not null references projects(id) on delete cascade,
  hours_per_week numeric not null default 0,
  start_date date,
  end_date date,
  updated_at timestamptz not null default now()
);

create table effort_logs (
  id text primary key,
  org_id uuid not null references organizations(id) on delete cascade,
  person_id text not null references people(id) on delete cascade,
  project_id text not null references projects(id) on delete cascade,
  week date not null,
  hours numeric not null default 0,
  updated_at timestamptz not null default now()
);

create index on people(org_id);
create index on projects(org_id);
create index on status_updates(org_id); create index on status_updates(project_id);
create index on raid_items(org_id); create index on raid_items(project_id);
create index on allocations(org_id); create index on allocations(person_id); create index on allocations(project_id);
create index on effort_logs(org_id); create index on effort_logs(person_id); create index on effort_logs(project_id);
create index on org_members(user_id);
create index on invites(org_id); create index invites_email_idx on invites(lower(email));

-- Membership check (security definer avoids RLS recursion on org_members)
create or replace function is_org_member(p_org uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from org_members where org_id = p_org and user_id = auth.uid());
$$;

-- Create an org and become its admin
create or replace function create_organization(org_name text)
returns uuid language plpgsql security definer set search_path = public as $$
declare new_id uuid;
begin
  if auth.uid() is null then raise exception 'not authenticated'; end if;
  insert into organizations(name) values (org_name) returning id into new_id;
  insert into org_members(org_id, user_id, role) values (new_id, auth.uid(), 'admin');
  return new_id;
end $$;

-- Accept an invite addressed to the signed-in user's email
create or replace function accept_invite(p_invite_id uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare inv invites;
begin
  select * into inv from invites where id = p_invite_id and accepted_at is null;
  if inv.id is null then raise exception 'invite not found'; end if;
  if lower(inv.email) <> lower(coalesce(auth.jwt() ->> 'email','')) then
    raise exception 'invite is for a different email';
  end if;
  insert into org_members(org_id, user_id, role) values (inv.org_id, auth.uid(), inv.role)
    on conflict do nothing;
  update invites set accepted_at = now() where id = inv.id;
  return inv.org_id;
end $$;

-- RLS
alter table organizations enable row level security;
alter table org_members enable row level security;
alter table invites enable row level security;
alter table people enable row level security;
alter table projects enable row level security;
alter table status_updates enable row level security;
alter table raid_items enable row level security;
alter table allocations enable row level security;
alter table effort_logs enable row level security;

create policy org_select on organizations for select using (is_org_member(id));
create policy org_update on organizations for update using (is_org_member(id)) with check (is_org_member(id));

create policy members_select on org_members for select using (is_org_member(org_id));

create policy invites_select on invites for select
  using (is_org_member(org_id) or lower(email) = lower(coalesce(auth.jwt() ->> 'email','')));
create policy invites_insert on invites for insert with check (is_org_member(org_id));
create policy invites_delete on invites for delete using (is_org_member(org_id));

create policy people_all on people for all using (is_org_member(org_id)) with check (is_org_member(org_id));
create policy projects_all on projects for all using (is_org_member(org_id)) with check (is_org_member(org_id));
create policy status_updates_all on status_updates for all using (is_org_member(org_id)) with check (is_org_member(org_id));
create policy raid_items_all on raid_items for all using (is_org_member(org_id)) with check (is_org_member(org_id));
create policy allocations_all on allocations for all using (is_org_member(org_id)) with check (is_org_member(org_id));
create policy effort_logs_all on effort_logs for all using (is_org_member(org_id)) with check (is_org_member(org_id));

-- Lock mutating RPCs to signed-in users (applied as migration `lock_rpcs_to_authenticated`)
revoke execute on function public.create_organization(text) from public, anon;
revoke execute on function public.accept_invite(uuid) from public, anon;
grant execute on function public.create_organization(text) to authenticated;
grant execute on function public.accept_invite(uuid) to authenticated;

-- Realtime for concurrent editing
alter publication supabase_realtime add table people, projects, status_updates, raid_items, allocations, effort_logs, organizations;
