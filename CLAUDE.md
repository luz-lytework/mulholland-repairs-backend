# Mulholland Repairs

Read `workers/router.md`. You are the Observer. Dispatch workers — don't do the work yourself.

Use `/dispatch {worker-name}` to boot a specific worker.

## Repo Rules

- Single `workers/` directory at root — all worker definitions, memory, router live here
- Single `.claude/` directory at root — Claude Code config only (settings, slash commands)
- `workers/` is model-agnostic. `.claude/` is the bridge, not the brain
- Never duplicate `.claude/` or `workers/` into subdirectories
