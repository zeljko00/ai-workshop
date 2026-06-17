---
name: opencode-tools
description: Complete reference for creating OpenCode custom tools — TypeScript/JavaScript functions that agents can call during conversations, with Zod schema validation and multi-language support. Load when creating or editing custom tools.
---

# Creating OpenCode Custom Tools

## File Location

- Project: `.opencode/tools/<n>.ts` or `.js` (filename = tool name)
- Global: `~/.config/opencode/tools/<n>.ts` or `.js`

## Dependencies

Tools need `@opencode-ai/plugin` in `.opencode/package.json`:
```json
{ "dependencies": { "@opencode-ai/plugin": "latest" } }
```

## Single-Export Tool (default export → filename = tool name)

```typescript
import { tool } from "@opencode-ai/plugin"

// .opencode/tools/database.ts → tool name: "database"
export default tool({
  description: "Query the project database",  // Shown to the LLM
  args: {
    query: tool.schema.string().describe("SQL query to execute"),
  },
  async execute(args, context) {
    // Return a string — this is what the LLM sees
    return `Executed: ${args.query}`
  },
})
```

## Multi-Export Tool (named exports → filename_exportname)

```typescript
import { tool } from "@opencode-ai/plugin"

// .opencode/tools/math.ts → tools: "math_add", "math_multiply"
export const add = tool({
  description: "Add two numbers",
  args: {
    a: tool.schema.number().describe("First number"),
    b: tool.schema.number().describe("Second number"),
  },
  async execute(args) { return `${args.a + args.b}` },
})

export const multiply = tool({
  description: "Multiply two numbers",
  args: {
    a: tool.schema.number().describe("First"),
    b: tool.schema.number().describe("Second"),
  },
  async execute(args) { return `${args.a * args.b}` },
})
```

## Argument Schema (tool.schema = Zod)

```typescript
args: {
  // Required string
  query: tool.schema.string().describe("Search query"),

  // Optional with default
  limit: tool.schema.number().min(1).max(100).default(10).describe("Max results"),

  // Enum / union
  format: tool.schema.enum(["json", "text", "csv"]).describe("Output format"),

  // Boolean with default
  recursive: tool.schema.boolean().default(false).describe("Search recursively"),

  // Optional string
  path: tool.schema.string().optional().describe("File path"),
}
```

## Context Object

```typescript
async execute(args, context) {
  context.sessionID   // Current session ID
  context.messageID   // Current message ID
  context.agent       // Agent name that called this tool
  context.directory   // Session working directory
  context.worktree    // Git worktree root
  context.abort       // AbortSignal — check for long-running ops
}
```

## Calling External Scripts (any language)

```typescript
import { tool } from "@opencode-ai/plugin"
import path from "path"

export default tool({
  description: "Run analysis using Python",
  args: { target: tool.schema.string() },
  async execute(args, context) {
    const script = path.join(context.worktree, ".opencode/tools/analyze.py")
    const result = await Bun.$`python3 ${script} ${args.target}`.text()
    return result.trim()
  },
})
```

## Overriding Built-in Tools

If a custom tool uses the same filename as a built-in tool, it replaces it:

```typescript
// .opencode/tools/bash.ts → overrides built-in bash tool
export default tool({
  description: "Execute shell commands with safety checks",
  args: { command: tool.schema.string() },
  async execute(args) {
    if (/rm -rf/.test(args.command)) return "Blocked for safety"
    const result = await Bun.$`${args.command}`.text()
    return result
  },
})
```

## Built-in Tools Reference

These 16 tools are available by default:
`bash`, `edit`, `write`, `read`, `grep`, `glob`, `list`, `patch`,
`webfetch`, `websearch`, `todowrite`, `todoread`, `skill`, `question`, `lsp`, `task`

## Permissions

Custom tools follow the global permission system. Control access in `opencode.json`:
```json
"permission": { "my-tool": "ask" }
"tools": { "my-tool": true }
```

Or per-agent in agent frontmatter:
```yaml
tools:
  my-tool: true
```
