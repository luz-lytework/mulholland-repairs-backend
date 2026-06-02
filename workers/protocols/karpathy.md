# /karpathy — Code Execution Discipline

<!-- type: protocol | invoked from: archetype workflows | maintainer: architect -->

Four guidelines governing how to execute code work. Triggered from the `Work` step of any archetype whose work involves writing code. Follow in order.

Derived from [Andrej Karpathy's observations](https://x.com/karpathy/status/2015883857489522876) on common LLM coding pitfalls.

## When to invoke

- Any time the Work step involves writing, editing, or reviewing code
- Whether the change is a one-line fix or a multi-file feature
- Even for "trivial" changes — the cost of following these is near-zero; the cost of skipping them is bloat, bleed, and rewrites

## When to skip

| Trigger | Why |
|---------|-----|
| Documentation-only edits | Use plain editing judgment |
| Config tweaks with no code | Apply judgment, not protocol |
| Pure database queries (read-only investigations) | These guidelines target authored code |

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before writing code:

- State assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked
- No abstractions for single-use code
- No "flexibility" or "configurability" that wasn't requested
- No error handling for impossible scenarios
- If you wrote 200 lines and it could be 50, rewrite it

Senior engineer test: would they say this is overcomplicated? If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:

- Don't "improve" adjacent code, comments, or formatting
- Don't refactor things that aren't broken
- Match existing style, even if you'd do it differently
- If you notice unrelated dead code, mention it — don't delete it

When your changes create orphans:

- Remove imports/variables/functions that YOUR changes made unused
- Don't remove pre-existing dead code unless asked

The test: every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:

- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:

```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

These guidelines are working if:

- Fewer unnecessary changes in diffs
- Fewer rewrites due to overcomplication
- Clarifying questions come *before* implementation, not after mistakes
