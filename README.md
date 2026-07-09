# PMO Tool — Resource Management

A self-contained, single-file web app for IT project-management resource planning:
capacity heatmap with over-allocation warnings, effort logging vs. plan, per-project
pages (scope, RAG status updates, RAID log), and a printable status report.

There is **no build step and no framework** — it's one static `index.html` file. That
makes it trivial to host on Vercel, GitHub Pages, Netlify, or any static server.

---

## Run it locally

Just open `index.html` in a browser. Or serve it (recommended, so it behaves exactly
like production):

```bash
npx serve .
# then open the printed http://localhost:3000
```

---

## Put it on GitHub

```bash
cd pmo-resource-tool
git init
git add .
git commit -m "Initial commit: PMO resource management tool"
# create an empty repo on github.com first, then:
git remote add origin https://github.com/<your-username>/<your-repo>.git
git branch -M main
git push -u origin main
```

---

## Deploy to Vercel

**Option A — from GitHub (easiest):**
1. Go to https://vercel.com → **Add New… → Project**.
2. Import the GitHub repo you just pushed.
3. Framework Preset: **Other** (there is no build). Leave Build Command empty and
   Output Directory as the repo root.
4. Click **Deploy**. You'll get a live URL, and every future `git push` redeploys.

**Option B — from your machine with the Vercel CLI:**
```bash
npm i -g vercel
cd pmo-resource-tool
vercel        # follow the prompts; accept the defaults
vercel --prod # promote to your production URL
```

`vercel.json` is included with `cleanUrls` enabled; no other configuration is needed.

---

## Data & storage (important)

The app stores its data in the **browser's local storage**, so on a hosted link the
data is **per-viewer** — each visitor gets their own copy that saves in their own
browser. On first load with nothing saved, it auto-loads a generic sample dataset so
the app is populated and explorable immediately.

- **Load / reset sample data:** ⋯ menu → *Load sample data*.
- **Clear everything:** ⋯ menu → *Clear all data*.
- **Move real data between browsers or backups:** ⋯ menu → *Export as JSON* / *Import
  from JSON*.

This static version is ideal for demos and single-user/single-browser use. A genuinely
shared, multi-user dataset (one source of truth for a whole team, with access control)
requires a hosted database and API — see the separate architecture sketch and SQL
schema if you go that route.

---

## Project structure

```
pmo-resource-tool/
├── index.html     # the entire app
├── vercel.json    # minimal static-hosting config
├── .gitignore
└── README.md
```

## License

No license file is included. Add one that fits your situation (e.g. keep the repo
private, or add an internal/organization license) before sharing publicly.
