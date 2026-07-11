# PMO Resource Management Tool — Workstream Handoff Brief

*Paste this into the Cowork project instructions (or keep it in the project folder) so Claude starts fully oriented.*

## What this is
A self-contained, single-file web app for IT project-management resource planning. One `index.html` (no build step, no framework, vanilla JS). It runs anywhere static files can be served (currently set up for GitHub + Vercel).

## Files in this workstream
- **index.html** — the entire app (also delivered as `capacity.html` earlier; identical content).
- **pmo-resource-tool.zip** — deploy-ready repo: `index.html`, `vercel.json` (`cleanUrls`), `.gitignore`, `README.md`.
- **pmo_resource_schema.sql** — PostgreSQL schema for a future server-backed version (tables, enums, triggers, roll-up views, access/roles).
- **server-backed-version-sketch.md** — architecture plan for going hosted/multi-team.

## How the app is built
- **Tabs:** Capacity (heatmap), Allocations, Effort, People, Projects. Project rows open a detail page (allocation mapping grid, plan-vs-actual variance, trends, Scope, Status updates/RAG, RAID log) with a pop-out printable/downloadable report.
- **Storage layer** auto-detects backend: Claude artifact storage → browser `localStorage` → in-memory. On first load with nothing stored, it **auto-seeds generic sample data**. On a published link, data is **per-browser**.
- **Data model:** people, projects, allocations, effort logs (actuals), status updates, RAID items, settings. Export/Import JSON in the ⋯ menu is the backup/restore + migration path.
- Key functions: `seedSample()` (sample data), `render()` (view router), `capacityView()` / `effortView()` / `projectDetailView()` / `allocationsView()`, `buildReportInner()` / `openReport()` (report), `importJson()` / archive in Settings.

## Decisions & conventions already made
- **De-branded / generic:** all CSC/Unisys logos and text removed; neutral bars mark top-left; app titled "PMO Tool - Resource Management." Sample projects are generic (Customer Portal Redesign, ERP Upgrade, etc.). *(This was done to demo to a general audience before showing the City of Santa Clara.)*
- **RAID** includes the full set: Risk, **Assumption**, Issue, Dependency (each with its own tag color).
- **Settings** hold the standard full-time week (for FTE) and the amber "warning line" %, plus a storage-usage meter and an effort-log **archive-to-CSV** tool.
- Must remain a **single, valid standalone HTML document** (has `<!DOCTYPE html>`/`<head>`/`<body>`) so it publishes correctly. The dropdown menu must NOT be nested inside a `<button>` (that broke it once).
- Edits are verified by extracting the `<script>` and running `node --check` before shipping.

## Current state
Feature-complete for its core job and deployable. Most recent adds: JSON Import, Assumption in RAID, storage meter + effort archive, de-branding, and the GitHub/Vercel packaging.

## Candidate next steps (not yet done)
- Portfolio "home" dashboard: one card per project (RAG, variance, open RAID, over-allocation flags).
- Per-person detail page mirroring the project page.
- Add a `LICENSE` to the repo (or keep private).
- If going server-backed: stand up `pmo_resource_schema.sql`, add `'Assumption'` to the `raid_type` enum to match the app, and repoint the storage layer to an API.

## Working on it in Cowork
Point Cowork at the folder containing `index.html`, keep the Claude Desktop app open so it can read/write locally, and describe the change. Preferred workflow: edit `index.html` in place, keep it a single file, and sanity-check the script parses before finishing.
