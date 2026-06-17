---
name: claude-settings
description: Complete reference for Claude Code settings.json — permissions, env, model defaults, hooks, output style, status line, MCP enablement. Load before editing any settings.json file.
---

# Configuring `settings.json`

`settings.json` is the central control file. It cascades across four scopes:

| Priority | File                                                     | Shared? |
|----------|----------------------------------------------------------|---------|
| 1 (top)  | `/etc/claude-code/managed-settings.json` (managed)       | org-wide |
| 2        | `.claude/settings.local.json` (project-local)            | no — gitignored |
| 3        | `.claude/settings.json` (project)                        | yes — committed |
| 4        | `~/.claude/settings.json` (user)                         | no       |

Higher-priority scopes override lower ones key-by-key (no deep merge of arrays —
`permissions.allow` from project **replaces** the one in user).

## Top-level keys

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",

  "model": "sonnet",                  // alias or full model ID
  "effortLevel": "medium",            // low | medium | high | xhigh | max
  "alwaysThinkingEnabled": false,     // extended thinking on every turn

  "outputStyle": "Default",           // built-in or custom name from .claude/output-styles/
  "editorMode": "emacs",              // emacs | vim
  "spinnerTipsEnabled": true,
  "includeCoAuthoredBy": false,       // append "Co-Authored-By: Claude…" to git commits

  "env": { "NODE_ENV": "development" },

  "autoMemoryEnabled": true,          // auto-memory writes to ~/.claude/projects/<hash>/memory/
  "claudeMdExcludes": ["**/node_modules/**/CLAUDE.md"],

  "permissions": { /* see below */ },
  "hooks":       { /* see claude-hooks skill */ },
  "statusLine":  { /* see claude-statusline skill */ },

  "enableAllProjectMcpServers": false,
  "enabledMcpjsonServers": ["context7"],
  "allowedMcpServers": [{ "serverName": "github" }],
  "deniedMcpServers":  [{ "serverName": "filesystem" }],

  "cleanupPeriodDays": 14,            // age threshold for orphan worktree GC
  "autoCompactEnabled": true,         // auto-summarize at ~80% context
  "apiKeyHelper": "/usr/local/bin/anthropic-key",  // path to script printing the API key
  "awsAuthRefresh": "aws sso login --profile dev"  // refresh AWS creds before Bedrock calls
}
```

## `permissions` block

```json
{
  "permissions": {
    "defaultMode": "default",            // default | acceptEdits | plan | bypassPermissions
    "allow": ["Bash(npm test:*)", "Read(./**)"],
    "ask":   ["Bash(git push:*)"],
    "deny":  ["Bash(rm -rf:*)", "Read(./.env)"],
    "additionalDirectories": ["../shared-lib", "~/projects/internal-docs"]
  }
}
```

### Rule grammar

| Form                          | Meaning                                    |
|-------------------------------|--------------------------------------------|
| `Bash(npm test:*)`            | Allow any `npm test ...` invocation        |
| `Bash(npm test)`              | Exact match — `npm test` with no args      |
| `Read(./src/**)`              | Gitignore-style glob (relative to project) |
| `Edit(./src/**/*.ts)`         | Restrict edits to TypeScript in `src/`     |
| `WebFetch(domain:github.com)` | Per-domain web fetch                       |
| `mcp__context7__*`            | All tools from an MCP server               |
| `Agent(review)`               | Subagent delegation by name                |

Precedence: **deny > ask > allow**. An empty `allow` list with `defaultMode:
"default"` means Claude asks for everything.

### `defaultMode`

| Mode                | What it does                                                 |
|---------------------|--------------------------------------------------------------|
| `default`           | Ask once per first-time tool use                              |
| `acceptEdits`       | Auto-accept file edits inside the workspace                   |
| `plan`              | Read-only — Claude can explore but not modify                 |
| `bypassPermissions` | Skip all prompts (use in CI / sandboxes only)                 |

`additionalDirectories` extends Claude's read/edit scope beyond the project root —
useful when your project has sibling repos or shared libraries.

## Output style

```json
{ "outputStyle": "Default" }
```

The value matches the `name:` frontmatter of a file in `.claude/output-styles/`,
or one of the built-ins: `Default`, `Explanatory`, `Learning`.

## API key & cloud auth

| Key              | Purpose                                                       |
|------------------|---------------------------------------------------------------|
| `apiKeyHelper`   | Path to a script that prints a fresh API key on stdout        |
| `awsAuthRefresh` | Command run before Bedrock requests to refresh AWS creds      |
| `forceLoginMethod` / `forceLoginOrgUUID` | Pin org / login flow for managed installs |

## Pitfalls

- **JSON-with-comments**: settings.json supports `//` and `/* */` comments, but
  *not all tools that read it do*. CI linting may need a strip-comments pass.
- **Array replacement, not merge**: if user settings have `allow: [A]` and project
  settings have `allow: [B]`, the project allow-list is **just `[B]`**. Keep
  shared rules in the project file; personal extras in `settings.local.json`.
- **`defaultMode: "bypassPermissions"`** in a committed file is a foot-gun —
  put it in `settings.local.json` if you really want it.
- Some keys (`forceLoginMethod`, managed policy fields) only take effect from
  the managed scope. Setting them in user/project scope is a no-op.
- Schema is forward-compatible: unknown keys are silently ignored, so a typo
  *won't* error — verify by running `claude config get <key>` after editing.
