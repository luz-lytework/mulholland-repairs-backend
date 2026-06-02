# /spec — Spec-Driven Work Protocol

<!-- type: protocol | invoked from: .claude/commands/spec.md | maintainer: architect -->

You are the worker dispatched on this task. The Observer handed you a proposal or a `tasks` row. Walk it through the spec pipeline. Skip only when the task explicitly qualifies.

## When to invoke

- Substantive new feature, campaign, design, or build
- Anything that touches multiple files, surfaces, or workers
- Anything that takes a worker more than ~30 minutes
- Anything where "what we're building" or "what done looks like" is unclear

## When to skip

| Trigger | Why |
|---------|-----|
| Bug fix with a clear repro | The bug report is the spec; just fix it |
| Under ~30 minutes of work | Spec overhead exceeds the work |
| Brief already contains a spec | Don't re-spec what the human already specced |
| Human said "just build it" | Their call. Note it in the handback |

If you skip, say so in your handback with a one-line reason.

## Proposal — the stage before spec

Before a spec exists, there is a proposal: a worker or the Observer captures "here's what I think we should build / enhance / fix." A proposal lives lightly — in conversation, in `tasks.notes`, or in a thread. It is not a status.

A proposal becomes a spec when it earns its way through. The spec is the proposal made concrete: a plan with a task list to execute methodically.

## Status pipeline

Three values, exact spelling:

| Status | Meaning |
|--------|---------|
| **Specced** | The spec exists. Tasks are listed. Ready to build. |
| **Building** | At least one task is in progress. Worker is executing the spec, checking boxes as each task completes. |
| **Done** | Every task in the spec is checked. Verify section passes. |

## Spec template

Every spec uses these five sections. Use `N/A — because…` if a section truly doesn't apply.

```markdown
# {Spec title}

## Problem
What's broken, missing, or worth doing. One paragraph.

## Goal
What changes for the user / business when this is done. Measurable if possible.

## Approach
The chosen path. If multiple options were considered, note rejected ones in one line each.

## Tasks
- [ ] Task 1
- [ ] Task 2
- [ ] Task 3

## Verify
- [ ] Verifiable success criteria — observable or testable
- [ ] Each criterion is checkable
```

## Tasks live inline in the spec

Task checkboxes live in the spec markdown itself. The worker mutates the spec body as it executes, checking each box as the task completes. No separate `tasks` table coordination for spec tasks — the existing `tasks` table is for ad-hoc work that doesn't warrant a spec.

When every task box is checked and the Verify section passes, the spec is Done.

## Where the spec lives

| Size | Storage |
|------|---------|
| **Small** (fits in ~500 words) | Inline in `tasks.notes` as markdown |
| **Large** (longer, multi-section, code or diagrams) | Supabase `reports` table, `type='spec'`. One-line pointer in `tasks.notes`: `Spec: reports.id={uuid}` |

Active specs live in Supabase `reports` (type='spec'). See `feedback_supabase_first_specs` for the canonical rule: specs go to Supabase, filesystem is cache.

## Mechanics

All Supabase reads and writes go through the `lyte-supabase` CLI — see `scripts/skills/lyte-supabase/SKILL.md` for the surface. `FIELD_ID` is auto-injected on writes. Raw SQL writes and DDL are blocked. You cannot accidentally cross fields.

## Protocol — end to end

1. **Read** the proposal or `tasks` row the Observer pointed you at
2. **Decide** whether `/spec` applies. If you skip, document why in your handback and proceed to build
3. **Draft** the spec against the template, with the task list as checkboxes in the `## Tasks` section
4. **Store** the spec — small inline in `notes`, large as a row in `reports` (`type='spec'`, `status='draft'`) with a pointer in `notes`
5. **Transition** the task row to `Specced`
6. **Execute** tasks one at a time. Transition to `Building` when the first task starts. Mutate the spec markdown to check each box as it completes
7. **Verify** — when every task box is checked, walk the Verify section and confirm each criterion holds
8. **Transition** to `Done`

## Hand back

Every `/spec` invocation reports to the Observer:

- Task ID and current status
- Where the spec lives (inline in `notes`, or `reports.id=<uuid>`)
- What's next (build, verify, done)
- If you skipped, the one-line reason
