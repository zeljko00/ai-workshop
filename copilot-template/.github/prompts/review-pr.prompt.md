---
description: 'Review the current branch changes against main'
agent: 'reviewer'
tools: ['read', 'search', 'execute']
argument-hint: 'Focus area (optional)'
---

Review the current PR/branch changes.

Run `git diff main --stat` to see changed files, then `git diff main` for the full diff.

Review for correctness, security, and missing error handling.
Focus on: ${input:focus:specific area to review or leave empty for full review}
