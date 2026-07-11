# Capacity — PMO Resource Management Tool

## What this is
A self-contained, single-file web app for IT project-management resource planning. Everything lives in one `index.html` — no build step, no framework, vanilla JS. Runs anywhere static files can be served (currently set up for GitHub + Vercel).

## Files in this repo
- **index.html** — the entire app.
- **pmo_resource_schema.sql** — the Supabase/PostgreSQL schema (multi-tenant, RLS, realtime). Mirror of applied migrations `pmo_resource_schema` + `lock_rpcs_to_authenticated`; keep in sync if the DB changes.
- **vercel.json** — static-hosting config (`cleanUrls`).
- **README.md** — run/deploy instructions (local, GitHub, Vercel).
- **.gitignore**
- **cowork-handoff-brief.md** — original workstream handoff notes this file was built from.
- `server-backed-version-sketch.md` (mentioned in the handoff brief) was superseded by the Supabase backend, done 2026-07-09.

## App structure
- **Tabs:** Capacity (heatmap), Allocations, Effort, People, Projects.
- Project rows open a **detail page**: allocation mapping grid, plan-vs-actual variance, trends, Scope, Status updates/RAG, RAID log — with a pop-out printable/downloadable report.
- **Storage layer** auto-detects backend in this order: **Supabase (signed in with an org)** → Claude artifact storage → browser `localStorage` → in-memory. Signed out = demo mode (auto-seeds generic sample data, per-browser). Signed in = live multi-user sync.
- **Supabase backend** (project `brlqkwrlzmmhjrwxvjnc`, "Capacity", us-west-2): email+password auth, orgs with invite-by-email, per-org RLS, realtime subscriptions for concurrent editing. Client code is the "supabase backend" section of the script: `boot()`, `enterOrg()`, `fetchAll()`, `flatten()`, `syncSupabase()`, `subscribeRealtime()`, `authAction()`. Sync is diff-based — `flatten()` maps nested app state (projects contain updates/raid) to relational rows; `syncSupabase()` upserts/deletes only what changed vs the `lastSynced` snapshot; last write wins. The publishable key in the file is safe to ship (RLS enforces access); never put a service-role key in the client.
- **Auth config note:** email-confirmation redirects use the Supabase project's Site URL — set it to the deployed URL (Supabase Dashboard → Auth → URL Configuration) when deploying.
- **Data model:** people, projects, allocations, effort logs (actuals), status updates, RAID items, settings. Export/Import JSON in the ⋯ menu is the backup/restore + migration path.

### Key functions (index.html)
- `render()` — line ~422, view router
- `capacityView()` — ~488
- `effortView()` — ~625
- `allocationsView()` — ~705
- `projectDetailView()` — ~843
- `buildReportInner(projId)` — ~1030
- `openReport()` — ~1070
- `seedSample()` — ~1203, sample data
- `importJson()` — ~1250

(Line numbers as of this writing — will drift as the file is edited; use function names to relocate.)

## Decisions & conventions
- **De-branded / generic:** no client logos or names in the app; neutral bars mark top-left; app titled "PMO Tool - Resource Management." Sample projects are generic (Customer Portal Redesign, ERP Upgrade, etc.) — this was done to demo to a general audience before showing a specific client.
- **RAID** includes the full set: Risk, **Assumption**, Issue, Dependency — each with its own tag color.
- **Settings** hold the standard full-time week (for FTE math), the amber "warning line" %, a storage-usage meter, and an effort-log archive-to-CSV tool.
- Must remain a **single, valid standalone HTML document** (`<!DOCTYPE html>` / `<head>` / `<body>`) so it publishes correctly as one file.
- **The dropdown menu must NOT be nested inside a `<button>`** — this broke it once before. Watch for this if touching the ⋯ menu markup.
- **Before shipping any edit:** extract the `<script>` block and run `node --check` on it to confirm it parses. Do this for every change, not just big ones.

## Working conventions for this project
- Edit `index.html` in place; keep it a single file (no splitting into separate JS/CSS files).
- Sanity-check the script parses (`node --check`) before considering an edit done.
- When in doubt about scope creep (e.g. adding a build step, framework, or backend), ask before doing it — the single-file/no-build constraint is intentional.

## Current state
Feature-complete and server-backed. Most recent add (2026-07-09): Supabase backend — relational schema with RLS applied, email+password auth, org create/invite flow, diff-based sync, realtime concurrent editing. Verified via simulated two-user SQL test (tenant isolation, invite accept, shared visibility) and security advisors.

## Candidate next steps (not yet done)
- Portfolio "home" dashboard: one card per project (RAG, variance, open RAID, over-allocation flags).
- Per-person detail page mirroring the project page.
- Add a `LICENSE` to the repo (or keep private).
- Supabase polish: set Site URL for email confirmation, per-field concurrent merge (currently row-level last-write-wins), member management UI (remove member, change role — `myRole` is tracked but unused), org switcher for users in multiple orgs.
