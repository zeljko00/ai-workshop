---
name: opencode-modes
description: Complete reference for creating OpenCode modes — switchable behavior profiles with custom models, tools, and prompts. Modes are like agents but for primary Tab-switchable interaction. Load when creating or editing modes.
---

# Creating OpenCode Modes

## File Location

- Project: `.opencode/modes/<n>.md` (filename = mode name)
- Global: `~/.config/opencode/modes/<n>.md`
- Inline: `opencode.json` under the `mode` key (same schema as agents)

## Modes vs Agents

| | Modes | Agents |
|-|-------|--------|
| Switching | `Tab` key or `/mode` | `@name` mention |
| Purpose | "How should AI behave" | "Who handles this task" |
| Scope | Primary conversation | Can run as subtasks |
| Built-in | Build, Plan | Build, Plan (same) |

## YAML Frontmatter Schema

Same as agents — modes use identical frontmatter:

```yaml
---
description: "What this mode does — shown in mode selector"

# MODEL (optional)
model: provider/model-id
temperature: 0.0-1.0
top_p: 0.0-1.0
steps: 30

# APPEARANCE
color: "#FF5733"    # Hex or theme color name

# CUSTOM PROMPT FILE (optional — alternative to inline body)
prompt: path/to/prompt.md

# TOOL ACCESS
tools:
  webfetch: false
  websearch: false

# PERMISSIONS
permission:
  bash:
    "npm test*": allow
    "*": ask
  edit: ask
---
```

## Body = System Prompt

```markdown
---
description: Refactoring mode — improve code without changing behavior
temperature: 0
---

You are in refactoring mode. Focus on code quality improvements.

Allowed: extract method, rename, reduce duplication, improve types.
Rules: NEVER change external behavior. Run tests before and after.
```

## Common Patterns

### Read-Only Investigation Mode
```yaml
---
description: Investigation mode — analyze without changes
tools:
  write: false
  edit: false
---
```

### Fast/Cheap Mode
```yaml
---
description: Quick mode — fast answers with a smaller model
model: anthropic/claude-haiku-4-5-20251001
steps: 10
---
```

### Restricted Build Mode
```yaml
---
description: Safe build — requires approval for all changes
permission:
  edit: ask
  bash:
    "*": ask
---
```

## Usage

- Switch: `Tab` key cycles through primary modes
- Select: `/mode` command shows mode picker
- Built-in: Build (full tools) and Plan (read-only) are always available
