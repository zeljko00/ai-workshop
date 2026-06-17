---
description: Generate a Conventional Commit message from staged changes
argument-hint: [optional extra context, e.g. ticket id]
allowed-tools: Read, Bash(git diff:*), Bash(git log:*), Bash(git status)
model: sonnet
---

Generate a Conventional Commit message for the currently staged changes.

- **Status:**     !`git status --short`
- **Staged stat:** !`git diff --cached --stat`
- **Staged diff:** !`git diff --cached`
- **Recent style sample:** !`git log -5 --pretty=format:"%s"`

## Format

```
<type>(<scope>): <subject>

<body — explain WHY, not WHAT>

<footer — BREAKING CHANGE / refs / Co-authored-by>
```

- Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`
- Subject: max 72 chars, imperative mood ("add", not "added"), no trailing period
- Body: blank line before, hard-wrap at 72 chars
- Follow the style of recent commits above

## Additional context

$ARGUMENTS

Output the commit message inside a single fenced code block, ready to paste.
