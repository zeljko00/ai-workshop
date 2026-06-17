---
description: 'Generate a conventional commit message from staged changes'
agent: 'ask'
tools: ['execute']
argument-hint: 'Additional context for the commit (optional)'
---

Generate a conventional commit message for staged changes.

Run `git diff --cached` to see the staged diff and `git diff --cached --stat` for the file list.

Format: `<type>(<scope>): <description>` — types: feat, fix, docs, style, refactor, perf, test, build, ci, chore.
Subject max 72 chars, imperative mood. Body explains WHY, not WHAT.

Additional context: ${input:context:why this change was made (optional)}
