---
name: opencode-plugins
description: Complete reference for creating OpenCode plugins — lifecycle hooks for tool interception, event handling, session tracking, auto-permissions, and custom tools via TypeScript/JavaScript. Load when creating or editing plugins.
---

# Creating OpenCode Plugins

## File Location

- Project: `.opencode/plugins/<n>.ts` or `.js` (auto-loaded at startup)
- Global: `~/.config/opencode/plugins/<n>.ts` or `.js`
- npm: add package name to `"plugin": []` in opencode.json

## Dependencies

Plugins need `@opencode-ai/plugin` in `.opencode/package.json`:
```json
{ "dependencies": { "@opencode-ai/plugin": "latest" } }
```
OpenCode runs `bun install` at startup automatically.

## Plugin Structure

```typescript
import type { Plugin } from "@opencode-ai/plugin"

export const MyPlugin: Plugin = async ({ client, $, project, directory, worktree }) => {
  // client  — OpenCode SDK client (localhost:4096)
  // $       — Bun shell API for executing commands
  // project — { id, worktree, vcs }
  // directory — current working directory
  // worktree  — git worktree root

  return {
    // Return an object with hook implementations (all optional)
  }
}
```

CRITICAL: The plugin function receives a SINGLE context object. Destructure what you need:
```typescript
// ✅ CORRECT
export const MyPlugin: Plugin = async ({ client, $ }) => { ... }

// ❌ WRONG — context is not the client
export const MyPlugin: Plugin = async (client) => { ... }
```

## Available Hooks

### tool.execute.before
Fires before any tool executes. Can modify arguments or block execution.
```typescript
"tool.execute.before": async (input, output) => {
  // input.tool      — tool name (string)
  // input.sessionID — session ID
  // input.args      — original arguments (read-only)
  // output.args     — mutable arguments (modify these to change behavior)
  // output.metadata — mutable metadata object

  // Block execution by throwing:
  if (input.tool === "bash" && /rm -rf/.test(output.args.command)) {
    throw new Error("Blocked dangerous command")
  }

  // Modify arguments:
  output.args.command = output.args.command + " --safe-mode"
}
```

### tool.execute.after
Fires after a tool completes. For logging, post-processing, chaining.
```typescript
"tool.execute.after": async (input, output) => {
  // input.tool, input.sessionID, input.args
  // output.title    — tool output title
  // output.output   — tool output content
  // output.metadata — metadata object

  if (input.tool === "edit") {
    const file = input.args?.filePath
    await $`npx prettier --write ${file}`  // Auto-format after edit
  }
}
```

### event
Reacts to lifecycle events. The event object has a `type` field.
```typescript
event: async ({ event }) => {
  switch (event.type) {
    case "session.created":   // New session started
    case "session.idle":      // Agent finished responding
    case "session.deleted":   // Session ended
    case "session.compacted": // Context was compacted
    case "session.error":     // Session error occurred
    case "file.edited":       // A file was edited
    case "permission.asked":  // Permission prompt shown
    case "permission.replied":// User responded to permission
    case "command.executed":  // Slash command was run
    case "message.updated":   // Message added or changed
    case "server.connected":  // MCP server connected
  }
}
```

Full event list: `command.executed`, `file.edited`, `file.watcher.updated`,
`installation.updated`, `lsp.client.diagnostics`, `lsp.updated`,
`message.part.removed`, `message.part.updated`, `message.removed`,
`message.updated`, `permission.asked`, `permission.replied`,
`server.connected`, `session.created`, `session.compacted`,
`session.deleted`, `session.diff`, `session.error`, `session.idle`,
`session.lock`, `session.lock.released`, `session.updated`

### chat.message
Fires when a message is sent. Can inspect or transform messages.
```typescript
"chat.message": async ({}, { message }) => {
  console.log(message.content)
}
```

### chat.params
Fires before LLM call. Can override model parameters.
```typescript
"chat.params": async ({ model, provider, message }, { temperature, topP, options }) => {
  temperature = 0.7
  options.custom = "value"
}
```

### permission.ask
Fires when permission is requested. Can auto-approve or deny.
```typescript
"permission.ask": async (perm, out) => {
  // Auto-allow git commands
  if (perm.tool === "bash" && perm.args?.command?.startsWith("git ")) {
    out.status = "allow"
  }
}
```

### config
Fires at startup. Can modify configuration programmatically.
```typescript
config: async (config) => {
  config.myPlugin = { enabled: true }
}
```

### tool (define custom tools inside plugins)
```typescript
import { tool } from "@opencode-ai/plugin"

return {
  tool: {
    myTool: tool({
      description: "Custom tool defined in a plugin",
      args: { input: tool.schema.string() },
      async execute(args) { return `Result: ${args.input}` }
    })
  }
}
```

### experimental.session.compacting
Customize context compaction behavior.
```typescript
"experimental.session.compacting": async (input, output) => {
  // Inject domain-specific context into compaction
  output.context = "Remember: this is a React project using Zustand for state."

  // Or replace the compaction prompt entirely:
  output.prompt = "Summarize this session focusing on code changes made."
}
```

## State Management

Use session-keyed Maps (not global variables) since multiple sessions can run:
```typescript
const sessions = new Map<string, { files: string[]; count: number }>()

export const MyPlugin: Plugin = async () => ({
  event: async ({ event }) => {
    const id = (event as any).properties?.id
    if (event.type === "session.created" && id)
      sessions.set(id, { files: [], count: 0 })
    if (event.type === "session.deleted" && id)
      sessions.delete(id)
  },
})
```

## Logging

Use `client.app.log()` instead of `console.log`:
```typescript
await client.app.log({ level: "info", message: "Plugin loaded" })
// Levels: debug, info, warn, error
```

## Common Patterns

### Auto-format after edits
```typescript
"tool.execute.after": async (input) => {
  if (input.tool === "edit" && input.args.filePath.endsWith(".rs"))
    await $`cargo fmt`.quiet()
}
```

### Desktop notification on completion
```typescript
event: async ({ event }) => {
  if (event.type === "session.idle")
    await $`osascript -e 'display notification "Done!" with title "OpenCode"'`
}
```

### Block writes to protected files
```typescript
"tool.execute.before": async (input, output) => {
  if ((input.tool === "edit" || input.tool === "write") &&
      output.args?.filePath?.includes("package-lock.json"))
    throw new Error("Cannot modify lock files directly")
}
```

## Load Order

1. npm plugins (from `"plugin"` array in config) — alphabetical
2. Global plugins (`~/.config/opencode/plugins/`)
3. Project plugins (`.opencode/plugins/`)

All hooks from all sources run in sequence.
