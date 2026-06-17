#!/bin/bash
# Validate git branch name against team conventions.
# Usage: ./check-branch-name.sh [branch-name]
set -euo pipefail
BRANCH="${1:-$(git branch --show-current 2>/dev/null || echo '')}"
[ -z "$BRANCH" ] && echo "ERROR: No branch" && exit 1
[[ "$BRANCH" =~ ^(main|develop|master)$ ]] && echo "OK: $BRANCH" && exit 0
[[ "$BRANCH" =~ ^release/v[0-9]+\.[0-9]+\.[0-9]+$ ]] && echo "OK: $BRANCH" && exit 0
[[ "$BRANCH" =~ ^(feature|fix|hotfix|chore|docs|refactor|test)/[a-z0-9][a-z0-9._-]*$ ]] && echo "OK: $BRANCH" && exit 0
echo "ERROR: '$BRANCH' — expected <type>/<description> (feature|fix|hotfix|chore|docs|refactor|test)" && exit 1
