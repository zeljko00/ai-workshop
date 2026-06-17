#!/bin/bash
# Validates the current git branch name against team conventions
# Pattern: <type>/<ticket>-<short-description>

BRANCH=$(git branch --show-current 2>/dev/null)
if [ -z "$BRANCH" ]; then
  echo "ERROR: Not on a git branch"
  exit 1
fi

# Allow main, develop, release branches
if [[ "$BRANCH" =~ ^(main|develop|release/.+)$ ]]; then
  echo "OK: $BRANCH (protected branch)"
  exit 0
fi

PATTERN="^(feature|fix|hotfix|chore|docs|refactor|test)/[A-Z]+-[0-9]+-[a-z0-9-]+$"
if [[ "$BRANCH" =~ $PATTERN ]]; then
  echo "OK: $BRANCH"
  exit 0
else
  echo "ERROR: Branch '$BRANCH' does not match pattern: <type>/<TICKET-123>-<description>"
  echo "  Valid types: feature, fix, hotfix, chore, docs, refactor, test"
  echo "  Example: feature/PROJ-123-add-login"
  exit 1
fi
