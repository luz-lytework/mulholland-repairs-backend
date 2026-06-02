#!/bin/bash
set -e
REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$REPO_ROOT"
if ! git rev-parse --is-inside-work-tree &>/dev/null; then exit 0; fi
if ! git remote | grep -q .; then exit 0; fi
BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
if [ "$BRANCH" = "HEAD" ]; then exit 0; fi
REMOTE=$(git config --get "branch.$BRANCH.remote" 2>/dev/null || echo "")
if [ -z "$REMOTE" ]; then
  if git push -u origin "$BRANCH" 2>/dev/null; then
    echo "Auto-pushed $BRANCH (set upstream to origin)" >&2
  else
    echo "Auto-push failed — could not push $BRANCH to origin" >&2
  fi
  exit 0
fi
LOCAL=$(git rev-parse "$BRANCH" 2>/dev/null)
REMOTE_REF=$(git rev-parse "$REMOTE/$BRANCH" 2>/dev/null || echo "")
if [ -z "$REMOTE_REF" ] || [ "$LOCAL" != "$REMOTE_REF" ]; then
  if git push 2>/dev/null; then
    AHEAD=$(git rev-list "$REMOTE/$BRANCH..$BRANCH" --count 2>/dev/null || echo "?")
    echo "Auto-pushed $AHEAD commit(s) on $BRANCH" >&2
  else
    echo "Auto-push failed on $BRANCH" >&2
  fi
fi
exit 0
