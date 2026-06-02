# Data Guide

*How to create rays, lytes, and views. The operational reference for building data structures in a field.*

Read [prima.md](prima.md) for the philosophy. Read [stack.md](../stack.md) for infrastructure. This document is the recipe book.

---

## Concepts

| Term | What it is | Database |
|------|-----------|----------|
| **Ray** | A data structure in a field (e.g., Workers, Task Board, Menu Items) | `rays` table |
| **Lyte** | An attribute/column of a ray (e.g., name, status, price) | `lytes` table |
| **Ray Entry** | A row of data when no source table exists | `ray_entry` table (JSONB) |
| **Ray View** | A saved filter/sort/group configuration | `ray_view` table |
| **Source Table** | A real Postgres table a ray reads from | e.g., `tasks`, `workers`, `conversations` |

---

## Two kinds of rays

### 1. Source-table rays (reads from existing table)

The ray is a lens over a real Postgres table. Lytes map to table columns via `source_column`. Data already exists — the ray just makes it visible.

**Example:** Task Board ray reads from `tasks` table.

```
Ray: Task Board
  source_table: "tasks"
  source_filter: {}
  Lytes:
    title    -> tasks.title
    status   -> tasks.status
    priority -> tasks.priority
    worker   -> tasks.worker
    due_date -> tasks.due_date
```

### 2. JSONB rays (no source table)

The ray stores data in `ray_entry` as JSONB. No migration needed. Flexible, immediate. Good for custom data structures that don't need typed columns.

**Example:** Lessons Index ray stores entries in ray_entry.properties.

```
Ray: Menu Items
  source_table: null
  Lytes:
    name     (text, required)
    price    (number)
    category (select: appetizer, main, dessert, drink)
    active   (checkbox)
```

---

## Creating a ray

### Via API

```
POST /api/fields/{slug}/rays
Content-Type: application/json

{
  "name": "Menu Items",
  "icon": "🍽️",
  "description": "Restaurant menu items",
  "source_table": null,
  "rays": [
    { "key": "name", "label": "Name", "type": "text", "required": true },
    { "key": "price", "label": "Price", "type": "number" },
    { "key": "category", "label": "Category", "type": "select",
      "options": [
        { "value": "appetizer", "label": "Appetizer" },
        { "value": "main", "label": "Main" },
        { "value": "dessert", "label": "Dessert" },
        { "value": "drink", "label": "Drink" }
      ]
    },
    { "key": "active", "label": "Active", "type": "checkbox" }
  ]
}
```

### Via lyte-supabase (from a worker)

```bash
# Create the ray
lyte-supabase insert --table rays --json \
  '{"field_id":"<FIELD_UUID>","name":"Menu Items","icon":"🍽️","source_table":null,"kind":"data","status":"active","sort_order":10}'

# Create lytes for the ray
lyte-supabase insert --table lytes --json \
  '[
    {"ray_id":"<RAY_UUID>","key":"name","label":"Name","type":"text","required":true,"sort_order":0,"source":"created"},
    {"ray_id":"<RAY_UUID>","key":"price","label":"Price","type":"number","sort_order":1,"source":"created"},
    {"ray_id":"<RAY_UUID>","key":"category","label":"Category","type":"select","sort_order":2,"source":"created","options":[{"value":"appetizer","label":"Appetizer"},{"value":"main","label":"Main"}]}
  ]'
```

---

## Lyte types

| Type | What it stores | Example |
|------|---------------|---------|
| `text` | Free text string | "Hummus Plate" |
| `number` | Numeric value | 12.00 |
| `select` | Single choice from options | "appetizer" |
| `multi_select` | Multiple choices from options | ["gluten-free", "vegan"] |
| `date` | ISO date or datetime | "2026-05-10" |
| `checkbox` | Boolean true/false | true |
| `url` | URL string | "https://example.com" |
| `email` | Email address | "chef@restaurant.com" |
| `person` | Name/identifier of a person or worker | "backend-developer" |
| `relation` | Reference to another ray entry | "<UUID>" |

---

## Lyte rules

- `key` must be snake_case: `a-z`, `0-9`, `_` only
- `key` must be unique within a ray
- `label` is the display name (any characters)
- `source_column` maps to a real table column (source-table rays only)
- `options` is required for `select` and `multi_select` types
- `required: true` means the lyte cannot be empty
- `sort_order` determines column display order (0 = first)

---

## Source filters

A ray with `source_table` can filter rows using `source_filter`. This is how one table produces multiple rays.

**Example:** Conversations and Notes both read from `conversations` table:

```
Conversations ray:
  source_table: "conversations"
  source_filter: { "is_note": false }

Notes ray:
  source_table: "conversations"
  source_filter: { "is_note": true }
```

Filter supports:
- Equality: `{ "status": "active" }` → `WHERE status = 'active'`
- Boolean: `{ "is_note": true }` → `WHERE is_note = true`
- Null: `{ "archived_at": null }` → `WHERE archived_at IS NULL`

---

## Creating entries (JSONB rays)

For rays with `source_table: null`, data lives in `ray_entry`:

```bash
# Via API
POST /api/fields/{slug}/rays/{rayId}/entries
{
  "title": "Hummus Plate",
  "properties": {
    "price": 12.00,
    "category": "appetizer",
    "active": true
  }
}

# Via lyte-supabase
lyte-supabase insert --table ray_entry --json \
  '{"ray_id":"<RAY_UUID>","field_id":"<FIELD_UUID>","title":"Hummus Plate","properties":{"price":12.00,"category":"appetizer","active":true}}'
```

---

## Allowed source tables

Only these tables can be used as `source_table`:

| Table | Has field_id | Common use |
|-------|-------------|-----------|
| `tasks` | Yes | Task boards, project tracking |
| `conversations` | Yes | Chat threads, notes |
| `workers` | Yes | Worker registry |
| `worker_memory` | Yes | Knowledge entries |
| `activity_feed` | Yes | Event logs |
| `reports` | Yes | Specs, proposals, audits |
| `lessons` | Yes | Validated patterns |
| `lanes` | Yes | Parallel execution tracks |
| `briefs` | Yes | Project briefs |
| `blog_posts` | Yes | Content publishing |
| `inspiration` | Yes | Reference material |
| `assessments` | Yes | Client assessments |

Any table not in this list will be rejected. If you need a new source table, create a migration first.

---

## The 12 innate rays

Every field is born with these rays (created during finalize):

| Ray | Source Table | Filter | Icon |
|-----|------------|--------|------|
| Workers | workers | — | ⚡ |
| Conversations | conversations | is_note=false | 💬 |
| Notes | conversations | is_note=true | 📝 |
| Lanes | lanes | — | 🔀 |
| Task Board | tasks | — | ✓ |
| Worker Memory | worker_memory | — | 🧠 |
| Activity Feed | activity_feed | — | 📡 |
| Reports | reports | — | 📋 |
| Lessons Index | null (JSONB) | — | 📚 |
| Field Spectrums | field_spectrums | — | — |
| Inspirations | inspiration | — | — |
| Audits/Blog Posts | — | — | — |

---

## Updating a ray

```
PATCH /api/fields/{slug}/rays/{rayId}
{
  "name": "New Name",
  "icon": "🎯",
  "description": "Updated description",
  "status": "archived"
}
```

- `source_table` is **immutable** — cannot be changed after creation
- Set `status: "archived"` to retire a ray (no hard delete)
- `sort_order` controls sidebar position

---

## The lifecycle

```
User request ("I want to track bookings")
  → Worker creates ray via API (source_table: null, JSONB)
  → User adds entries, patterns emerge
  → If data grows: promote to real table (migration)
  → Ray's source_table updated, same lytes, same UI
  → Data is now typed, indexed, fast
```

JSONB first, prove the shape, then crystallize. This is the Create → Sustain → Transform cycle from prima.md applied to data.

---

## Prism handlers (functional layer)

> Note: this section describes the new prism layer. The earlier sections of this doc still describe the ray-as-top-level model; a full rewrite is queued separately. For now: rays nest under prisms (`Field → Prism → Ray → Lyte`), and prisms can host **handlers** — typed functions that run at the prism level for cross-ray logic, computed views, and external-view orchestration.

A handler is a TypeScript module exporting a default `PrismHandler`:

```ts
// src/prisms/<template_slug>/handlers/<name>.ts
import type { PrismHandler } from "@/lib/prism-handlers/types";

const handler: PrismHandler<ParamsType, ResultType> = {
  auth: "service",  // "anonymous" | "portal" | "service"
  async handle(ctx, params) {
    // ctx.field_ids[]  — fields this call is scoped to
    // ctx.prism_id     — the prism instance
    // ctx.template_slug — which template
    // ctx.supabase     — service-role client
    // ctx.auth_subject — user/portal id or null

    return { /* ... */ };
  },
};

export default handler;
```

**Registering a template's handlers** — `src/prisms/<slug>/index.ts` exports a `handlers` map. Add the template to `src/prisms/registry.ts`. The loader resolves invocations via this registry.

**Invocation** — `POST /api/prisms/{prism_id}/handlers/{handler_name}` with body `{params?: unknown}`. The runtime looks up the prism's `template_slug`, loads the handler, checks auth, builds context, and returns JSON. Each call is logged to `activity_feed` with type `prism_handler.invoked`.

**Auth posture** — handlers declare their auth requirement; the runtime rejects calls that don't meet it:

| Mode | Use for |
|---|---|
| `anonymous` | Public external views (booking widgets, public forms) |
| `portal` | Customer portal / member-only actions (future) |
| `service` | Dashboard + internal invocations (default for now) |

**Errors** — handlers throw `ValidationError(msg)` for 422 responses; other thrown errors become 500 with sanitized client message and full server-side log.

---

## The Memory Prism — first reference template

The Memory Prism is the first deployed template in the lattice catalog. Use it as the canonical example when authoring new prisms.

- **Template slug**: `memory`
- **HQ instance**: prism `91329dab-2cfd-4bf4-a015-c1bef6de0038` (installed in lyteworks field)
- **Source tables**: `memories` (atoms across scopes), `knowledge` (shared per-field pool replacing per-worker silos)
- **Code**: `src/prisms/memory/handlers/{query,write,log-knowledge,activate,synthesize,promote-wisdom}.ts`
- **Spec**: `reports.id=458b4c92-0f32-43e8-a19e-c7a56ddb012c` (parent), `reports.id=16d9a8a7-a3df-4899-89ae-ad2f6d5f15d7` (Phase 5 wire-up)

### Three active scopes (v1)

| Scope | What it holds | When it activates |
|---|---|---|
| `field` | Project state, decisions, voice/preferences for *this* field | When you're in the field |
| `worker` | Lessons a specific worker learned in this field | On dispatch |
| `archetype` | Wisdom that travels with the archetype | On dispatch |

`heart` is a valid scope value in the schema but **reserved for the Guiding Lyte** — not queried in v1. When GL ships, the activate caller passes the user's GL field id alongside the current field, and activate returns the GL's memories as the operator's cross-field set.

### Boot wire-up — harness adapters

The activate handler is invoked at conversation boot by whichever harness is running. Each adapter calls the same API; the render is harness-specific.

| Harness | Adapter | What it does |
|---|---|---|
| Dashboard chat | `scripts/chat-api.cjs` — `activateMemorySpectrum()` | Prepends the spectrum markdown to the user message before the SDK forwards to the LLM |
| Claude Code (operator console) | `.claude/hooks/memory-activate.cjs` — UserPromptSubmit hook | Reads prompt from stdin, calls activate, emits spectrum markdown on stdout for context injection |
| Worker dispatch (within any harness) | `workers/boot-sequence.md` Step 3.5 | Describes the activate call with `dispatched_worker` + `archetype_slugs` — harness-agnostic contract |

**Failure mode** (all adapters): silent empty spectrum + warning log. Conversation proceeds without the spectrum.

### Autocatalytic loop

Every activate call updates `last_used_at` on the returned memory atoms. The Keeper later prunes atoms with stale `last_used_at` and low `use_count` (synthesize handler), and promotes patterns repeated across atoms into lessons or archetype wisdom.

---

## The three documents

```
prima.md       — why rays and lytes exist (philosophy)
data-guide.md  — how to create them (this document)
stack.md       — what infrastructure is available
```
