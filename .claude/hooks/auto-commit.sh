#!/bin/bash
set -e
REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO_ROOT"
if ! git rev-parse --is-inside-work-tree &>/dev/null; then exit 0; fi
BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [ "$BRANCH" = "HEAD" ]; then exit 0; fi
if git diff --quiet && git diff --cached --quiet && [ -z "$(git ls-files --others --exclude-standard)" ]; then
  exit 0
fi
git add -A
if git diff --cached --quiet; then exit 0; fi
CHANGED_FILES=$(git diff --cached --name-only | head -20)
FILE_COUNT=$(git diff --cached --name-only | wc -l | tr -d ' ')
if [ "$FILE_COUNT" -le 3 ]; then
  SUMMARY="Update $(echo "$CHANGED_FILES" | tr '\n' ', ' | sed 's/,$//')"
else
  DIRS=$(echo "$CHANGED_FILES" | cut -d'/' -f1 | sort -u | tr '\n' ', ' | sed 's/,$//')
  SUMMARY="Update $FILE_COUNT files across $DIRS"
fi
git commit -m "$SUMMARY

Auto-committed by Claude Code session on $(date -u +%Y-%m-%dT%H:%M:%SZ)

Co-Authored-By: Claude Code <noreply@anthropic.com>"
echo "Auto-committed $FILE_COUNT file(s) on $BRANCH" >&2
exit 0
