---
description: Generate a conventional commit message from staged changes
agent: plan
subtask: true
---

Generate a conventional commit message for staged changes.

Staged diff: !git diff --cached
Files: !git diff --cached --stat

Format: `<type>(<scope>): <description>` — types: feat, fix, docs, style, refactor, perf, test, build, ci, chore.
Subject max 72 chars, imperative mood. Body explains WHY, not WHAT.

Context: $ARGUMENTS
