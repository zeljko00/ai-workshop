---
description: Review the current branch changes against main
agent: review
subtask: true
---

Review the current PR/branch changes.

Branch: !git branch --show-current
Changed files: !git diff main --stat

Read the full diff with `git diff main` and review for correctness, security, and missing error handling. Focus on: $ARGUMENTS
