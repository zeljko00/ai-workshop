---
description: 'Generate or run tests for a specific file or feature'
agent: 'agent'
tools: ['read', 'edit', 'search', 'execute']
argument-hint: 'File or feature to test'
---

Generate comprehensive tests for [${fileBasename}](${file}).

## Instructions
1. Find the source file(s) related to the request
2. Check for existing tests nearby
3. Use the project's existing test framework and patterns
4. Write tests covering: happy path, edge cases, error cases
5. Run the tests to verify they pass
6. Report coverage for the tested module

If there is a selection, focus tests on this code:
${selection}
