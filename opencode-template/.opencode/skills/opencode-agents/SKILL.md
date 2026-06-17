---
name: opencode-agents
description: Complete reference for creating and configuring OpenCode agents — custom AI personas with specific tools, permissions, models, and prompts. Load this skill when creating, editing, or troubleshooting agent definitions.
---

# Creating OpenCode Agents

## File Location

- Project: `.opencode/agents/<name>.md` (filename becomes agent name)
- Global: `~/.config/opencode/agents/<name>.md`
- Alternative: defined inline in `opencode.json` under the `agent` key

## Agent Types

- `mode: primary` — Tab-switchable, handles main conversation. OpenCode ships with Build and Plan.
- `mode: subagent` — invoked via `@name` mention or delegated to via the `task` tool. Runs in isolated context.

## Complete YAML Frontmatter Schema

```yaml
---
# REQUIRED
description: "One-line description shown in the UI and used for agent discovery"

# AGENT TYPE (default: primary)
mode: primary | subagent

# MODEL OVERRIDE (optional — defaults to global model config)
model: provider/model-id          # e.g., "anthropic/claude-sonnet-4-20250514"

# GENERATION PARAMETERS (optional)
temperature: 0.0-1.0              # Lower = focused, higher = creative. Default: model-specific
top_p: 0.0-1.0                    # Alternative to temperature for controlling randomness
steps: 30                         # Max agentic loop iterations. Default: ~unlimited for primary

# UI APPEARANCE (optional)
color: "#FF5733"                   # Hex color or theme name: primary, secondary, accent,
                                   # success, warning, error, info
hidden: false                      # If true, agent doesn't appear in agent list

# CUSTOM SYSTEM PROMPT FILE (optional — alternative to inline prompt below)
prompt: path/to/prompt.md          # Relative to config file location

# TOOL ACCESS (optional — map, not array)
# true = enabled, false = disabled. Unmentioned tools follow global config.
tools:
  bash: true
  edit: true
  write: true
  read: true
  grep: true
  glob: true
  list: true
  patch: true
  webfetch: true
  websearch: true
  todowrite: true
  todoread: true
  skill: true
  question: true
  lsp: true
  task: true                       # Enable/disable subagent delegation
  mymcp_*: false                   # Wildcard: disable all tools from "mymcp" MCP server

# PER-AGENT PERMISSIONS (optional — overrides global permission config)
permission:
  edit:
    "**/*.md": allow
    "src/**": ask
    "*": deny
  bash:
    "git *": allow
    "npm test*": allow
    "rm *": deny
    "*": ask

# PROVIDER-SPECIFIC OPTIONS (optional — passed through to model)
reasoning_effort: high             # For OpenAI reasoning models
---
```

## System Prompt (body after frontmatter)

Everything after the `---` closing fence is the system prompt. Write it in Markdown.

```markdown
---
description: My custom agent
mode: subagent
---

You are a [role]. Your job is to [task].

## Guidelines
- Guideline 1
- Guideline 2

## Rules
- Rule 1
- Rule 2
```

## Common Patterns

### Read-Only Agent (Code Reviewer)
```yaml
tools:
  write: false
  edit: false
  bash: false
permission:
  bash:
    "git diff*": allow
    "git log*": allow
    "*": deny
```

### Documentation Writer (restricted edits)
```yaml
permission:
  edit:
    "**/*.md": allow
    "**/*.mdx": allow
    "*": ask
```

### Investigation Agent (no modifications)
```yaml
tools:
  write: false
  edit: false
permission:
  bash:
    "npm test*": allow
    "grep *": allow
    "*": ask
```

### Agent with Different Model
```yaml
model: anthropic/claude-haiku-4-5-20251001
temperature: 0
steps: 10
```

## Inline Config (alternative to .md files)

```json
// opencode.json
{
  "agent": {
    "my-agent": {
      "description": "My agent",
      "mode": "subagent",
      "model": "anthropic/claude-sonnet-4-20250514",
      "prompt": ".opencode/prompts/my-agent-prompt.md",
      "tools": { "bash": false },
      "permission": { "edit": "ask" }
    }
  }
}
```

## Usage

- Switch primary agents: `Tab` key
- Invoke subagent: type `@agent-name` in your message
- Create via CLI: `opencode agent create` (interactive wizard)
- List agents: shown in TUI status bar

## Built-in Agents

- **Build** — primary, all tools enabled, makes changes
- **Plan** — primary, read-only, analysis and planning only
