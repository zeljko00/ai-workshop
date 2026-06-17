---
description: Generate or run tests for a specific file or feature
---

Generate comprehensive tests for: $ARGUMENTS

## Current test status
!npm test -- --silent 2>&1 | tail -10

## Instructions
1. Find the source file(s) related to the request
2. Check for existing tests nearby
3. Write tests covering: happy path, edge cases, error cases
4. Follow existing test patterns and frameworks in this project
5. Run the tests to verify they pass
