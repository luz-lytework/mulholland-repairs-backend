#!/bin/bash
# Stop hook — scans worker knowledge files for the Keeper-synthesis flag.
#
# Per the framework: workers write knowledge during work and append
# `<!-- keeper-synthesis-needed -->` when a learning is significant. The
# Keeper then reads flagged files, compresses them into lessons, and
# updates the worker's context.md. Without an automated trigger this
# step never fires, and knowledge accumulates untended.
#
# This hook prints a warning at end-of-session if any flags exist.
# It never blocks — soft enforcement, visible nudge.

set -e

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
MEMORY_DIR="$REPO_ROOT/.lyte/memory"
# Only standalone-line flags count. Matching the token inside prose
# (framework docs, synthesis session logs, historical entries) produces
# false positives that would keep the hook permanently red.
FLAG_REGEX='^[[:space:]]*<!-- keeper-synthesis-needed -->[[:space:]]*$'

if [ ! -d "$MEMORY_DIR" ]; then
  exit 0
fi

flagged_count=0
flagged_summary=""
while IFS= read -r file; do
  if grep -Eq "$FLAG_REGEX" "$file" 2>/dev/null; then
    count=$(grep -Ec "$FLAG_REGEX" "$file" 2>/dev/null || echo 0)
    worker=$(basename "$(dirname "$file")")
    flagged_summary+="   - $worker ($count flag(s))"$'\n'
    flagged_count=$((flagged_count + 1))
  fi
done < <(find "$MEMORY_DIR" -name knowledge.md -type f 2>/dev/null)

if [ "$flagged_count" -eq 0 ]; then
  exit 0
fi

# Warn to stderr so Claude Code surfaces it at session end
{
  echo ""
  echo "Keeper synthesis pending"
  echo "   $flagged_count worker(s) have flagged knowledge for synthesis:"
  echo -n "$flagged_summary"
  echo ""
  echo "   Dispatch the Knowledge Manager to synthesize:"
  echo "   /dispatch knowledge-manager"
  echo ""
  echo "   This compresses flagged knowledge into lessons and refreshes"
  echo "   the affected workers' context.md files."
  echo ""
} >&2

exit 0
