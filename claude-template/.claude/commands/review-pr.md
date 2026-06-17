---
description: Review the current branch's changes against main using the @review subagent
argument-hint: [optional focus area, e.g. "security" or "performance"]
allowed-tools: Read, Grep, Glob, Bash(git:*), Agent(review)
model: opus
---

Review the current PR/branch changes.

- **Branch:** !`git branch --show-current`
- **Base:**   !`git merge-base HEAD main 2>/dev/null || echo "main"`
- **Stats:**  !`git diff main...HEAD --stat`
- **Files touched:** !`git diff main...HEAD --name-only`

Read the full diff with `git diff main...HEAD`, then delegate to the **@review** subagent.
Ask it to focus on: $ARGUMENTS (default: correctness, security, missing error handling).

When the subagent finishes, summarize the top 3 findings inline so the user sees them
without having to expand the subagent transcript.
