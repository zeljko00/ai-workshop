---
description: Generate or run tests for a specific file, function, or feature
argument-hint: <file or feature description>
allowed-tools: Read, Edit, Write, Grep, Glob, Bash(npm test:*), Bash(npx jest:*), Bash(pytest:*)
model: sonnet
---

Generate comprehensive tests for: $ARGUMENTS

## Current test status
!`npm test --silent 2>&1 | tail -15`

## Instructions

1. Find the source file(s) related to the request — use Grep/Glob if not given a path.
2. Check for existing tests nearby (`*.test.ts`, `*.spec.ts`, `tests/`).
3. Write tests covering: **happy path**, **edge cases**, **error cases**.
4. Follow the existing test framework and style in this project — do not introduce a new one.
5. Run the new tests to confirm they pass before reporting back.
