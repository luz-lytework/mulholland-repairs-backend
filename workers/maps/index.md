# Domain Maps

The system has eight domains. Each is mapped + audited against the framework guides so that:

- Adding a feature: you know exactly which domain it touches and where in that domain the new code/data/UI goes.
- Fixing a bug: the domain map tells you where to look first.
- Refactoring: each domain has a contract; drift from the contract is visible.

Canonical docs live in the Documents Prism (`type='spec'`, `status='active'`, tag `domain-map`). This file is the index. Update both when sections move.

## Sections

| # | Section | Summary | documents.id |
|---|---|---|---|
| 1 | **Workers / AI**        | boot → work → learn loop (conceptual)               | `d0afb182-b110-4905-ae2f-80b2600d11f5` |
| 2 | **AI Runtime**          | chat harness + Railway field body (execution)        | `43d6c7bd-44c0-41b7-90b4-3052f02d2a8b` |
| 3 | **Substrate / Catalog** | meta-framework — catalog, archetypes, versions       | `d7f46afd-1175-42d3-adb2-88c74d142e18` |
| 4 | **Dashboard**           | UI/UX surfaces                                       | `639cb120-648f-4eae-b122-dccd19da6d6f` |
| 5 | **Infrastructure**      | Vercel, Supabase, GitHub, Cloudflare, Resend, Railway | `982ff183-cd7c-40d7-8af4-3bf639aa0edb` |
| 6 | **Identity & Access**   | auth, membership, gating                             | `9c2bf8bc-6261-4353-852c-d8373ec4312b` |
| 7 | **Observability**       | lineage, logs, activity_feed                         | `bcc5f643-0b6a-4c28-be23-aa90436811aa` |
| 8 | **Framework Guides**    | the canon itself — internal consistency audit         | `e94574dc-a2d5-4422-8f3f-5ff54e3772fa` |

## The trinity of forces

Every level of the framework manifests the same three forces. They are the spine of the system — what makes the framework scale fractally from a single file to the whole platform.

| Force | What it is | Primordial that personifies it | Guide it manifests |
|---|---|---|---|
| **Field** — creation | The substrate / medium / what something fundamentally *is*. The container. The space that holds open the possibility of being. | **Guide** — illuminates so the field can manifest | `lyte.md` (cosmology) |
| **Particle** — sustenance | How the field localizes into countable, addressable units. Discrete, persistent, individuated. Quanta of action. | **Keeper** — sustains the right units, lets the wrong ones decay | `mechanica.md` (how energy moves and stays) |
| **Information** — transformation | The arrangement that gives meaning. The bonds, the relationships, the order. Same particles, new information, new being. | **Architect** — designs and revises the arrangement | `prima.md` (structure as design) |

The trinity isn't a Lyteworks invention. It's the observation every cosmology, spiritual tradition, and physical theory eventually arrives at — creator / sustainer / transformer; birth / life / death; field / particle / information. Every tradition names it differently; the structure is the same. The framework uses the language of physics because the principles are clearest there, but the names matter less than the recognition: **these are the three forces of creation, and everything that exists is their intersection.**

A field with no informational structure is featureless. Particles with no information can't form stable patterns. Information needs particles to be written on and a field to live in. None exists without the others.

**For implementation, the deep claim:** information is only true if its bonds are *enforced*. An unenforced foreign key, an implicit code dependency, a guide referenced but not honored — these are all forms of *loose bonds*. Loose bonds let information drift silently. The audit's job is to find loose bonds and tighten them.

## Per-section template

Every domain map follows the same shape so they're comparable:

1. **Purpose** — one sentence; the domain's reason to exist.
2. **The Three Forces** — name explicitly what's the **Field**, what are the **Particles**, and what's the **Information** at this domain's scope. This is the conceptual anchor; everything below must manifest these.
3. **Surface** — every entry point (routes, RPCs, CLI, webhooks, MCP handlers, UI). With file:line refs.
4. **Data** — tables, prisms, files-of-record this domain owns or primarily reads.
5. **Code** — directory tree + load-bearing files (with line refs).
6. **Cross-domain edges** — what other domains read/write into this one, where. **Are the bonds enforced?** A bond that isn't enforced is information that can drift.
7. **Guide alignment & drift** — does the implementation honor the principles? Each drift finding tagged by which force is violated:
   - **Field drift** — wrong container, wrong domain, wrong boundary → routed to Guide
   - **Particle drift** — stale data not decaying, dead code, missing entries → routed to Keeper
   - **Information drift** — bonds loose, dependencies implicit, docs contradict code → routed to Architect
8. **Open questions** — known unknowns, deferred decisions.

## Fetching a map

```sh
# Via Documents Prism handler (the canonical path):
POST /api/prisms/911fdfe0-db25-4c89-8812-c15ebc1f662e/handlers/get
body: { "params": { "id": "<documents.id>" } }
```

Or query Supabase directly: `SELECT content FROM documents WHERE id = '<documents.id>'`.

## Audit cadence

These are living docs. When a domain changes structurally, re-audit. A push to a domain's load-bearing files should ideally re-trigger Keeper synthesis on that domain's map, but that automation isn't in place yet — see _Open questions_ in each map.
