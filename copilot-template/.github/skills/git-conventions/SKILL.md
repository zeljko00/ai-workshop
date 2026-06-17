---
name: git-conventions
description: 'Enforces team git workflow — branch naming, conventional commits, PR process, release tagging. Includes reference docs and validation scripts.'
---

# Git Conventions

## Branch Naming
Pattern: `<type>/<ticket>-<short-description>` — e.g., `feature/PROJ-123-add-login`, `fix/PROJ-456-null-pointer`
Valid types: `feature`, `fix`, `hotfix`, `chore`, `docs`, `refactor`, `test`
Validate with: `scripts/check-branch-name.sh`

## Commit Messages
Conventional Commits format. Full spec in `references/commit-format.md`.

## PR Workflow
1. Branch from `main` → naming convention → conventional commits → push → PR → review → squash merge

## Release
`release/v1.2.3` branch → update CHANGELOG → `git tag -a v1.2.3` → push tag
