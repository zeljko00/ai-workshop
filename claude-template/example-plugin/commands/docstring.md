---
description: Add docstrings to the given file using the @docstring-writer subagent
argument-hint: "<file>"
allowed-tools: Read, Agent(docstring-writer)
---

Delegate to the **@docstring-writer** subagent to document the public symbols of:

$ARGUMENTS

When invoked from a plugin install, this command will appear as
`/example-plugin:docstring`.
