#!/usr/bin/env bash
# Validate that a branch name follows the project's convention.
# Usage:  check-branch-name.sh [branch]   (default: current branch)
# Exit codes: 0 OK, 1 invalid.
set -euo pipefail

BRANCH="${1:-$(git rev-parse --abbrev-ref HEAD)}"

if [[ "$BRANCH" =~ ^(main|master|develop|HEAD)$ ]]; then
  exit 0
fi

PATTERN='^(feature|fix|hotfix|chore|docs|refactor|test|release)\/[A-Z]+-[0-9]+-[a-z0-9-]+$'

if [[ "$BRANCH" =~ $PATTERN ]]; then
  echo "✓ '$BRANCH' is a valid branch name"
  exit 0
fi

cat <<EOF >&2
✗ '$BRANCH' is not a valid branch name.

Expected: <type>/<TICKET-ID>-<short-description>
Types:    feature, fix, hotfix, chore, docs, refactor, test, release
Examples: feature/PROJ-123-add-login
          fix/PROJ-456-null-pointer
EOF
exit 1
