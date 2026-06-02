# Field Setup Checklist

*A complete, repeatable process for spinning up a new field.*

*Produced by: Architect | Updated 2026-04-25*

---

## Overview

Field creation is automated via the dashboard. When a user clicks "New Field":

1. Supabase field record is created with 8 innate rays
2. GitHub repo is generated from the `lyte-workers` template (Lyte-Works org)
3. Vercel project is created with `{slug}.lyte.works` subdomain
4. The Guide runs onboarding — discovers, designs, names the field

This checklist documents what each layer contains and how to verify.

---

## 1. Automated Provisioning (POST /api/fields)

### What happens automatically:

- [x] Field record in `fields` table (name, slug, owner_id, status)
- [x] Owner added to `field_members` with role "owner"
- [x] 8 innate rays seeded (Workers, Conversations, Notes, Lanes, Task Board, Worker Memory, Activity Feed, Lessons Index)
- [x] GitHub repo created from `Lyte-Works/lyte-workers` template
- [x] `SYNC_SECRET` set on the repo for the sync workflow
- [x] Vercel project created, linked to the GitHub repo
- [x] `{slug}.lyte.works` subdomain assigned
- [x] Field record updated with `github_repo`, `github_repo_id`, `vercel_project_id`, `website_url`

### What the Guide does during onboarding:

- [ ] Asks who the user is (drives, pursuits — not job title)
- [ ] Asks about each pursuit (what's alive, what's stuck, tools used)
- [ ] Asks if they have an existing repo
- [ ] Asks about existing systems (notes, journals, apps)
- [ ] Asks what to track — each answer becomes a ray
- [ ] Selects workers from the 21 archetypes
- [ ] Writes `workers/alignment.md` (field-specific)
- [ ] Writes `workers/router.md` (custom dispatch table)
- [ ] Writes `workers/{spectrum}/{worker}.md` Field Extension sections
- [ ] Writes `stack.md` (field tech context)
- [ ] Creates custom rays via `POST /api/fields/{slug}/rays`
- [ ] Names the field via `PATCH /api/fields/{slug}`

---

## 2. Worker Files

Each worker has a `.md` file in its spectrum directory:

```
workers/
  CLAUDE.md                 # Points AI to router.md
  alignment.md              # Field alignment principles
  router.md                 # Observer dispatch table
  boot-sequence.md          # Worker boot protocol
  lookup-routes.md          # Address book — where to find what
  context.md                # Field-level context
  essence.md                # Human-facing field description
  genesis.md                # Archetype map
  lyte.md                   # Guide primordial's manifestation — cosmology
  patterns.md               # Cross-cutting patterns index
  stack.md                  # Tech stack reference
  prima/                    # Architect primordial's domain — structure
    prima.md                # Manifestation: how prima crystallizes into form
    data-guide.md           # Sub-guide: data layer
  mechanica/                # Keeper primordial's domain — flow
    mechanica.md            # Manifestation: how energy moves through form
    coding-guide.md         # Sub-guide: code execution discipline
    design-guide.md         # Sub-guide: frontend / design
  primordials/
    guide.md
    architect.md
    keeper.md
  software-engineering/
    alignment.md            # Spectrum alignment
    frontend-developer.md
    backend-developer.md
    ui-designer.md
    code-reviewer.md
    security-analyst.md
    devops-engineer.md
  strategy/
    alignment.md
    business-strategist.md
    research-analyst.md
    product-manager.md
  communications/
    alignment.md
    marketing-strategist.md
    content-writer.md
    performance-marketer.md
    brand-designer.md
    pr-manager.md
  operations/
    alignment.md
    sales-lead.md
    financial-analyst.md
    people-manager.md
    legal-advisor.md
```

Worker files are generic. Field-specific content goes in `## Field Extension` sections, written by the Guide during onboarding.

---

## 3. Memory Structure

```
.lyte/
  memory/
    {worker-name}/
      context.md            # Orientation — what this worker knows about this field
      knowledge.md          # Work log with decisions and learnings
      lessons/
        {pattern-name}.md   # Reusable patterns extracted by the Keeper
    patterns.md             # Field-wide patterns (written by Keeper)
    {spectrum}/
      patterns.md           # Spectrum-wide patterns
```

Memory directories are created lazily — workers create their own `context.md` on first boot (Full Boot). The Keeper synthesizes `knowledge.md` into `lessons/` over time.

---

## 4. Connecting an Existing Repo

When a user has their own codebase:

1. User installs the Lyte Workers GitHub App: https://github.com/apps/lyte-workers/installations/new
2. User clicks the `+` button on the fields grid → picks "Connect existing repo" → enters `owner/repo` and (optionally) their live site URL.
3. `POST /api/fields` runs with `{ mode: "connect", repoUrl, websiteUrl?, provisionVercel? }`:
   - Detects the existing stack (Netlify / Vercel / Render / etc.) via `detectRepoStack()`
   - `connectExistingRepo()` pushes framework files if missing (never overwrites):
     - `CLAUDE.md`, `.claude/settings.json`, `workers/alignment.md`, `stack.md`
     - Framework files: `workers/lyte.md`, `workers/prima/prima.md`, `workers/mechanica/mechanica.md`, `workers/router.md`, `workers/CLAUDE.md`
     - 3 primordials: `workers/primordials/guide.md`, `architect.md`, `keeper.md`
     - `.github/workflows/sync-workers.yml` (always overwritten — canonical)
     - Spectrum workers are NOT pre-loaded — the Architect creates them during onboarding
   - `SYNC_SECRET` and RAG secrets set on the repo
   - Railway service created (Claude runtime — always needed regardless of stack)
   - Vercel is **skipped** by default if a frontend host was detected; opt-in only
   - Cloudflare `{slug}.lyte.works` DNS skipped when there's no Vercel project
4. Field record updated with `github_repo`, `github_repo_id`, `existing_stack`, `was_connected = true`
5. In `finalize`, the repo is **never** renamed when `was_connected = true` — the user's repo name is preserved

> The old `POST /api/fields/{slug}/connect-repo` endpoint is deprecated (410 Gone). All connect work happens at field-creation time now — the orphan template repo bug it caused is gone.

---

## 5. Sync Pipeline

```
Worker writes file → git commit + push → GitHub Action triggers
→ POST /api/sync/workers → Supabase upsert (workers, worker_memory)
```

The sync workflow (`.github/workflows/sync-workers.yml`) triggers on push to `main` when `workers/**/*.md`, `agents/**/*.md`, `.lyte/**/*.md`, or `fields/**/*.md` change.

---

## 6. Supabase Schema (key tables)

| Table | Purpose |
|-------|---------|
| `fields` | Business/project records |
| `field_members` | Access control (owner, builder, viewer) |
| `rays` | Data structures in a field |
| `lytes` | Attributes of a ray |
| `ray_entry` | JSONB storage for rays with no source_table |
| `workers` | Worker definitions (synced from GitHub) |
| `worker_memory` | Context, knowledge, lessons (synced from GitHub) |
| `conversations` | Chat threads with `claude_session_id` |
| `messages` | Chat content |
| `tasks` | Task board |
| `lanes` | Parallel work (git worktrees) |
| `activity_feed` | Field activity log |

---

## 7. Verification

After field creation, verify:

### Supabase
- [ ] Field record exists with correct slug and owner
- [ ] 8 innate rays present
- [ ] Owner is in `field_members`

### GitHub
- [ ] Repo exists at `Lyte-Works/{slug}` (private)
- [ ] `SYNC_SECRET` is set in repo secrets
- [ ] `.github/workflows/sync-workers.yml` is present
- [ ] `workers/` directory has all framework files

### Vercel
- [ ] Project exists and is linked to the GitHub repo
- [ ] `{slug}.lyte.works` resolves
- [ ] Auto-deploy from `main` is active

### Chat
- [ ] Guide onboarding fires on first visit
- [ ] Guide can write `workers/alignment.md` and `workers/router.md`
- [ ] Guide can create rays via API
- [ ] Guide can name the field via PATCH
