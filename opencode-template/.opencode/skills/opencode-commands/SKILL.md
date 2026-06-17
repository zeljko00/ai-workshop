---
name: opencode-commands
description: Complete reference for creating OpenCode slash commands — reusable prompt templates with dynamic variables, shell injection, file inclusion, and agent routing. Load when creating or editing commands.
---

# Creating OpenCode Commands

## File Location

- Project: `.opencode/commands/<n>.md` (filename becomes `/command-name`)
- Global: `~/.config/opencode/commands/<n>.md`

## YAML Frontmatter Schema

```yaml
---
# REQUIRED
description: "Shown in the / command menu"

# OPTIONAL
agent: build                        # Which agent runs this (build, plan, or custom agent name)
model: provider/model-id            # Override model for this command
subtask: true                       # Run as isolated subtask (doesn't pollute main context)
---
```

## Dynamic Content Syntax

### User Arguments
| Syntax | Description | Example |
|--------|------------|---------|
| `$ARGUMENTS` | Everything after the command | `/test LoginComponent` → `$ARGUMENTS` = `LoginComponent` |
| `$1`, `$2`, `$3` | Positional arguments | `/deploy staging v2.1` → `$1`=staging, `$2`=v2.1 |
| `$NAMED_VAR` | Named variable (user prompted if missing) | `$ISSUE_NUMBER` |

### Shell Injection
| Syntax | Description |
|--------|------------|
| `!command` | Executes command, injects stdout into prompt |

Examples:
```markdown
!git diff --cached                    # Inject staged diff
!git branch --show-current            # Inject current branch name
!npm test -- --silent 2>&1 | tail -10 # Inject test output (last 10 lines)
!cat package.json                     # Inject file content via shell
```

### File Inclusion
| Syntax | Description |
|--------|------------|
| `@filename` | Includes file contents inline |

Example: `@package.json` embeds the contents of package.json.

## Complete Example

```markdown
---
description: Generate a conventional commit message from staged changes
agent: plan
subtask: true
model: anthropic/claude-haiku-4-5-20251001
---

Generate a commit message for these staged changes:

## Staged diff
!git diff --cached

## Files changed
!git diff --cached --stat

Write a conventional commit message: `<type>(<scope>): <description>`
Types: feat, fix, docs, style, refactor, perf, test, build, ci, chore
Subject max 72 chars, imperative mood.

Additional context: $ARGUMENTS
```

## Patterns

### Command that routes to a specific agent
```yaml
agent: review
subtask: true
```

### Command that uses a cheap model for simple tasks
```yaml
model: anthropic/claude-haiku-4-5-20251001
subtask: true
```

### Command that injects live project data
```markdown
!npm run lint 2>&1 | head -30
!npm test -- --coverage --silent 2>&1 | tail -20
```

## Usage

- Invoke: type `/command-name` in chat (with optional arguments after)
- List: type `/` to see all available commands
- Arguments: `/test LoginComponent` passes "LoginComponent" as `$ARGUMENTS`
