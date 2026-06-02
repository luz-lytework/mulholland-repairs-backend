# Lookup Routes

The Observer's address book — *where to look* when the prompt calls for it, not what to load by default.

Memory and context loading are opt-in. Read this file once; query the right surface only when the current prompt's intent makes it relevant. Never prepend full content to a turn unless the operator explicitly asks (e.g. `/recall`, "summarize the boot spec", a screenshot of an existing doc).

## Memory recall

The Memory Prism's `activate` handler returns a four-scope spectrum (heart / field / worker / archetype) filtered by tag overlap with the prompt.

- Endpoint: `POST /api/prisms/91329dab-2cfd-4bf4-a015-c1bef6de0038/handlers/activate`
- Params: `{prompt, current_field_id, dispatched_worker?, archetype_slugs?}`
- Storage: `memories` table — 142 rows for lyteworks (as of 2026-05-29)
- Heart scope is reserved for the Guiding Lyte; not queried in v1

**How activate decides:** the handler tokenizes the prompt and queries `memories WHERE tags && classified_tags`. If no scope has matches, it returns empty arrays and nothing prepends to the user message. The relevance gate IS the tag overlap — no separate classifier wrapped around it.

Stricter relevance (semantic similarity, top-k, validation weighting) is the Semantic Memory Prism spec — until that ships, tag overlap is what we have.

## Documents (specs, briefs, research, blogs)

The Documents Prism owns all written artifacts. Handlers: `list`, `get`, `create`, `update`, `archive`, `render_md`.

- Endpoint: `POST /api/prisms/911fdfe0-db25-4c89-8812-c15ebc1f662e/handlers/<name>`
- Storage: `documents` table
- Types: `report`, `spec`, `proposal`, `brief`, `sop`, `audit`, `review`, `analysis`, `research`, `blog`
- Render: `render_md` returns HTML compiled via remark for the dashboard's doc-prose styles
- Fire when: looking up specs in flight, briefs, architectural decisions, or rendering a doc for display

## Prism catalog (installable templates)

- Endpoint: `GET /api/prism-templates`
- Storage: `prism_templates` table
- `maintainer` field: `hq` (built by Lyteworks), `community` (open contributions, future), `field:<slug>` (one-off built at a specific field's request)
- `ui_component`: registry key in `src/prisms/registry.ts` (`PRISM_UI_REGISTRY`) — non-null routes the dashboard's `/prisms/<id>` path to a custom UI

## Field's installed prisms

- Endpoint: `GET /api/fields/<slug>/prisms`
- Storage: `prisms` table, filtered by `field_id` + `status='active'`
- Install: `POST /api/fields/<slug>/prisms/install` with `{template_slug}`

## Ray data (the legacy sheets-view path)

Used by the default sheets view when a prism declares no `ui_component`.

- Endpoint: `GET /api/fields/<slug>/rays/<rayId>?limit=N&cursor=ISO`
- Storage: each ray's `source_table` (see `ALLOWED_SOURCE_TABLES` in the route)
- Memories ray uses `source_field_id` instead of `field_id` (overridden via `FIELD_SCOPE_COLUMNS` in the same route)
- Industries is platform-global — no field scoping at all

## Worker boot

Two cases — see `workers/boot-sequence.md`:
- **Full Boot** (first time or worker file changed): read alignment + spectrum alignment + worker file + framework guides
- **Selective Boot** (returning): read `context.md` only

Worker files at `workers/<spectrum>/<worker_name>.md` carry HTML-comment metadata (`<!-- archetype: ... -->`, `<!-- force: ... -->`).

## Framework propagation across fields

Lyteworks is a GitHub template repo. New fields are created with the same workers/ tree. To pull updates after they're added here:

```sh
git remote add upstream https://github.com/Lyte-Works/lyteworks.git   # one-time
git fetch upstream
git merge upstream/main -- workers/                                    # pull just the framework tree
```

Field-specific files (`context.md`, the field's own worker variants, `alignment.md` after the field customized it) stay local. The framework files (`lyte.md`, `prima/`, `mechanica/`, `patterns.md`, `stack.md`, `boot-sequence.md`, `lookup-routes.md`) get refreshed from the template.

## Framework guides — when to reach

Guides are reached for on demand, not auto-loaded at boot. The principles flow downstream: every operational guide opens by restating the philosophy it inherits, so the worker can trace up when needed.

| File | Primordial | When to reach |
|---|---|---|
| `workers/mechanica/coding-guide.md` | ↳ Keeper | About to write or review code |
| `workers/prima/data-guide.md` | ↳ Architect | About to design data |
| `workers/mechanica/design-guide.md` | ↳ Keeper | About to design interface |
| `workers/protocols/karpathy.md` | — | Before any non-trivial code change |
| `workers/patterns.md` | — | Field-specific preferences or persistence rules |
| `workers/stack.md` | — | Tech-stack reference / table catalog |
| `workers/mechanica/mechanica.md` | Keeper (flow) | New system design, axiom dispute (rarely needed at routine work) |
| `workers/prima/prima.md` | Architect (structure) | New data structure design, structural dispute (rare) |
| `workers/lyte.md` | Guide (cosmology) | Framework extension, foundational dispute (rare) |
| `workers/router.md` | — | Observer only — never read by a booted worker |

## Specs in flight

Query: `documents WHERE type='spec' AND status='active' AND field_id=<lyteworks>`.

Current active specs:
- Semantic Memory Prism (RAG embeddings) — `documents.id=7ddb4e5b-fb22-4cee-aeaa-004bfc106b03`
- Field provisioning innate prisms backfill — `documents.id=33f620a0-6578-4219-8f58-1a6cd8c0a572`
- Worker Boot v2 (`requires:` + selective re-entry) — saved in Documents > Specs
- Field-side custom UI request flow — saved in Documents > Specs (this introduced the maintainer='field:<slug>' pattern)

