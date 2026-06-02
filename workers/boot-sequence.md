# Boot Sequence

Read `.lyte/memory/<worker>/context.md`. That is identity + field state + where-to-find-things. Then act.

## First boot (context.md doesn't exist, or worker file changed)

Read once:
- `workers/alignment.md`
- `workers/<spectrum>/alignment.md` (if exists)
- `workers/<spectrum>/<worker>.md`

Then write `.lyte/memory/<worker>/context.md` in this shape:

```markdown
# <Worker Name> — Context

## Identity
One sentence: who I am, what I serve.

## Field
- Field: <slug>
- Vision: <what this field is building>
- Active work: <2-4 bullets>
- Recent decisions: <bullets>

## What I reach for
| Reach for                          | When                          |
|------------------------------------|-------------------------------|
| mechanica/coding-guide.md          | Writing or reviewing code     |
| prima/data-guide.md                | Designing data                |
| Memory Prism activate              | Prompt suggests past matters  |

## Operative lessons
The 3-7 lessons that actually shape my judgment here. One line each.

## Last updated
<ISO date>
```

## On demand

| Reach for | When |
|---|---|
| `mechanica/coding-guide.md` | About to write or review code |
| `prima/data-guide.md` | About to design data |
| `mechanica/design-guide.md` | About to design interface |
| Memory Prism `activate` | Prompt suggests past decisions matter |
| `protocols/karpathy.md` | Before any non-trivial code change |
| `lyte.md` / `prima.md` / `mechanica.md` | New system design, axiom dispute — *rare; principles are already inherent in the operational guides* |

## Force Full Boot

If any source file (`alignment.md`, spectrum alignment, worker `.md`) has changed since the last context.md was written, or it's been more than ~7 days.
