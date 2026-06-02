# Stack

## Database

Supabase `lncnhoubnqgdfqgpksvc`. Fields → rays → lytes → information.

**Core**

| Table | What |
|-------|------|
| `fields` | Businesses/projects (id, name, slug, owner_id, github_repo_id, provider, model, railway_service_id, vercel_deploy_status, railway_deploy_status) |
| `field_members` | User ↔ field membership and roles |
| `field_spectrums` | Spectrum definitions per field (colors, themes) |
| `users` | User profiles and auth metadata |

**Data Layer (rays / lytes)**

| Table | What |
|-------|------|
| `rays` | Data structures in a field (id, field_id, name, source_table, icon) |
| `lytes` | Attributes of a ray (id, ray_id, key, label, type, source_column) |
| `ray_entry` | JSONB storage when source_table is null (id, ray_id, title, properties) |
| `ray_view` | Saved view configs (id, ray_id, name, layout, filters, sorts, group_by) |

**Workers**

| Table | What |
|-------|------|
| `workers` | Agents (id, name, slug, spectrum, field_id, content, catalog_id) |
| `worker_memory` | What workers know (worker_id, field_id, type, name, content) |
| `worker_skills` | Skills assigned to a worker |

**Phase 2 Catalog (meta-framework — what a field IS)**

| Table | What |
|-------|------|
| `archetypes` | The 21 portable worker identities (id, force, default_spectrum, traits[], default_skills[], is_primordial) |
| `skills_catalog` | Reusable skill primitives (slug, triggers[], compatible_workers[]) |
| `worker_catalog` | Canonical worker definition per archetype (slug, archetype, content, repo_url, version) |
| `worker_catalog_versions` | Full version history of `worker_catalog.content` (catalog_id, version, content, edited_by) |
| `field_templates` | Spawn recipes (slug, archetype_set[], seed_substrate_version, default_spectrums[]) |
| `substrate_versions` | Published framework snapshots (`phase2-<sha7>`; PK is version text) |
| `substrate_files` | Path + content + sha256 per substrate version |
| `substrate_adoptions` | Per-field substrate version pin (field_id, version, adopted_at) |
| `lineage_events` | Immutable system-state ledger — every catalog mutation logged |

**Content**

| Table | What |
|-------|------|
| `conversations` | Chat threads (id, field_id, title, is_note, claude_session_id, messages JSONB) |
| `messages` | Chat content (conversation_id, role, content) |
| `message_attachments` | Files/images attached to messages |
| `tasks` | Task board (id, field_id, title, status, priority, worker) |
| `lanes` | Parallel work (id, field_id, name, branch, status) |
| `lessons` | Proven knowledge (field_id, title, worker, scope) |
| `reports` | Persisted reports and specs (field_id, title, worker, content) |
| `briefs` | Project briefs and summaries |
| `sops` | Standard operating procedures |

**Activity**

| Table | What |
|-------|------|
| `activity_feed` | Timeline of events across a field |
| `assessments` | Prospect/client assessments |
| `audits` | AI visibility audit results |

**Other**

| Table | What |
|-------|------|
| `migration_requests` | Pending schema migration requests |
| `industries` | Industry taxonomy |
| `inspiration` | Design/content inspiration references |
| `visual_overrides` | Per-field UI customization overrides |
| `blog_posts` | Blog content for the marketing site |

## How to Build

### Create a data structure (ray)

```sql
INSERT INTO rays (field_id, name, source_table, kind, icon, sort_order, status)
VALUES ('{field_id}', 'Bookings', null, 'data', '📅', 10, 'active')
RETURNING id;

INSERT INTO lytes (ray_id, key, label, type, options, required, sort_order, source)
VALUES
  ('{ray_id}', 'guest_name', 'Guest', 'text', '[]', true, 0, 'created'),
  ('{ray_id}', 'check_in', 'Check In', 'date', '[]', true, 1, 'created'),
  ('{ray_id}', 'status', 'Status', 'select',
    '[{"value":"confirmed","label":"Confirmed"},{"value":"pending","label":"Pending"}]',
    false, 2, 'created');
```

`source_table = null` → data in ray_entry (JSONB, instant). Set `source_table` to a real table name for typed storage.

### Add a column (lyte)

```sql
INSERT INTO lytes (ray_id, key, label, type, sort_order, source)
VALUES ('{ray_id}', 'price', 'Price', 'number', 5, 'created');
```

### Lyte types

text, number, select, multi_select, date, checkbox, url, email, person, relation

### Persist a report

```sql
INSERT INTO reports (field_id, title, worker, content)
VALUES ('{field_id}', '{title}', '{worker}', '{markdown}')
ON CONFLICT (field_id, title) DO UPDATE SET content = EXCLUDED.content, updated_at = now();
```

### Schema changes

Migration files only. Never DDL via execute_sql.

```
./scripts/new-migration.sh <description>
supabase db push --linked
supabase gen types typescript --project-id lncnhoubnqgdfqgpksvc > src/lib/database.types.ts
```

## Tech Stack

TypeScript, Next.js (App Router), Tailwind CSS, Supabase, Vercel, Resend, GitHub.

No local dev server — push to GitHub, Vercel auto-deploys. No node_modules locally.
