# Field Patterns

<!-- All workers read this at boot. Write here when a human states a preference or decision that applies to every worker, not just one. -->

## Human Preferences
- Prefers casual, direct tone — no jargon, no corporate speak
- Write for non-technical audiences — outcome-focused, not process-focused
- Prefers bold visual identity — not subtle, not minimalist
- Prefers larger type scales (14px+ body text)
- Prefers bundled PRs over many small ones for refactors
- Never ask which worker to use — auto-invoke based on the task

## Brand Decisions
- Primary accent: Cyan (#CCFFFF)
- Secondary accent: Purple (#EECCFF)
- Background: Deep navy (#03061A)
- Surface: #0A0E2A
- Font: Geist Sans + Geist Mono
- Voice: Bold, direct, plays on light/dark metaphor, "lyte" wordplay

## Workflow Preferences
- No local dev server — push to GitHub, Vercel auto-deploys
- No node_modules on Brandon's local machine — disk space is limited. On Railway (the production container), node_modules IS installed and all dependencies are available. The `lyte-*` skill CLIs (lyte-supabase, lyte-github, lyte-vercel, lyte-railway, lyte-browser) are on PATH and work on Railway — use them freely via bash.
- Single `workers/` directory at root — never duplicate into subdirectories
- Single `.claude/` directory at root — Claude Code config only
- Always follow full boot sequence when dispatching workers, never summarize
- Observer never writes code or does worker tasks directly — always dispatch, even for "quick fixes"
- Knowledge synthesis happens AFTER worker completes, not before dispatch. Observer checks entry count post-work and dispatches Knowledge Manager in the background if ≥10 unsynthesized entries.

## Data Persistence

### Written artifacts: Documents Prism (Supabase, single source of truth)
- Every report, proposal, spec, brief, sop, audit, review, research doc, or blog goes to the **Documents Prism** via its `create` handler — a row in the `documents` table.
- Single source of truth — no filesystem mirror. The Memory Prism brief made this explicit: *"memory belongs to the field, not the AI client."* The same applies to documents.
- `type` enum: `report | spec | proposal | brief | sop | audit | review | analysis | research | blog`.
- `status` lifecycle: `draft → active → final` (or `archived` / `superseded`).
- Workers fetch via the prism's `list` / `get` / `render_md` handlers — not via filesystem reads.
- Prism id: `911fdfe0-db25-4c89-8812-c15ebc1f662e`.
