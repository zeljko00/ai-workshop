---
name: git-conventions
description: Team git workflow — branch naming, Conventional Commits, PR process, release tagging. Loads when committing, branching, releasing, or reviewing PRs.
---

# Git Conventions

## Branch Naming

Pattern: `<type>/<ticket>-<short-description>` — e.g., `feature/PROJ-123-add-login`.
Valid types: `feature`, `fix`, `hotfix`, `chore`, `docs`, `refactor`, `test`, `release`.

Validate a name with `scripts/check-branch-name.sh <branch>` (exit 0 = valid).

## Commit Messages

Conventional Commits 1.0. Full spec in [`references/commit-format.md`](references/commit-format.md).

Short version: `<type>(<scope>): <imperative subject ≤72 chars>`

## PR Workflow

1. Branch from `main` following naming convention
2. Conventional commits, signed if the project requires it
3. Push → open PR → request review → squash-merge
4. PR title must itself be a valid Conventional Commit subject (it becomes the squash message)

## Release

```
git switch -c release/v1.2.3 main
# update CHANGELOG.md, bump version files
git commit -am "chore(release): v1.2.3"
git tag -a v1.2.3 -m "v1.2.3"
git push origin release/v1.2.3 --tags
```

Then open a PR `release/v1.2.3 → main`. CI cuts the artifact when the tag is pushed.
