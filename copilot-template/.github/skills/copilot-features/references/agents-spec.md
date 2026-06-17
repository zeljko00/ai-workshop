# Custom Agents — Complete Specification

## File Format

Agents are Markdown files with YAML frontmatter. They use the `.agent.md` extension (or `.md` in the `agents/` folder).

```markdown
---
name: my-agent
description: 'What this agent does and its domain expertise'
tools: ['read', 'edit', 'search']
---

# Agent Instructions

Your detailed prompt goes here in Markdown...
```

## YAML Frontmatter Properties

### All-platform properties

| Property | Type | Required? | Default | Description |
|----------|------|-----------|---------|-------------|
| `description` | string | **Yes** | — | Explains the agent's purpose. Shown in agent picker UI. 50–150 chars recommended. |
| `name` | string | No | filename | Unique identifier, 1–50 chars. Used for deduplication across levels. |
| `tools` | string[] or string | No | all tools | Tool names/aliases the agent can use. `["*"]` = all, `[]` = none. |
| `target` | `'vscode'` or `'github-copilot'` | No | both | Limit agent to a specific environment. Omit for both. |
| `metadata` | object | No | — | Arbitrary name/value string pairs for custom use. |

### VS Code properties

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `model` | string or string[] | Current model | AI model to use. Array = prioritized fallback list, tries in order. |
| `argument-hint` | string | — | Placeholder text shown in chat input when agent is selected. |
| `handoffs` | object[] | — | Buttons to chain to another agent (see Handoffs below). |
| `user-invokable` | boolean | `true` | Controls visibility in agent dropdown. |
| `disable-model-invocation` | boolean | `false` | Prevents auto-invocation as a subagent. |
| `agents` | string[] | — | Subagent names this agent can invoke. `["*"]` = all, `[]` = none. |

### Org/Enterprise level only

| Property | Type | Description |
|----------|------|-------------|
| `mcp-servers` | object | MCP server configurations (YAML format). **NOT available at repo level.** |

### Deprecated properties

| Property | Replaced By | Notes |
|----------|------------|-------|
| `infer` | `user-invokable` + `disable-model-invocation` | Still accepted but should not be used in new agents. |

### user-invokable and disable-model-invocation Matrix

| `user-invokable` | `disable-model-invocation` | Behavior |
|-------------------|---------------------------|----------|
| `true` (default) | `false` (default) | Visible in `@` menu AND auto-invocable as subagent |
| `true` | `true` | Only visible in `@` menu, never auto-invoked |
| `false` | `false` | Only auto-invocable, hidden from `@` menu |
| `false` | `true` | Effectively disabled |

## Agent Prompt Body

The Markdown content below the frontmatter is the agent's prompt/instructions.

- **Max length:** 30,000 characters
- **Format:** Standard Markdown
- **Tool references in body:** Use `#tool:<tool-name>` syntax (e.g., `#tool:githubRepo`)
- **File references:** Use standard Markdown links with relative paths

### Writing Effective Prompts

- Start with "You are a [role] specialist focused on..."
- Define clear responsibilities
- Specify what the agent should and should NOT do
- Include output format expectations
- Mention which files/patterns to focus on
- Use imperative mood

## Tools Configuration

### Enable all tools (default when omitted)
```yaml
# Both equivalent:
tools: ['*']
# or simply omit the tools property
```

### Enable specific tools (cross-platform safe)
```yaml
tools: ['read', 'search', 'edit', 'execute']
```

### Include MCP server tools
```yaml
tools: ['read', 'edit', 'github/create_issue', 'some-mcp/tool-name']
```

### Disable all tools (read-only agent)
```yaml
tools: []
```

### 7 Cross-Platform Tool Aliases

These work across VS Code, CCA, and CLI. Each maps to different underlying tools per environment.

| Primary Alias | Compatible Aliases | CCA Mapping | Purpose |
|--------------|-------------------|-------------|---------|
| `execute` | `shell`, `Bash`, `powershell` | `bash` or `powershell` | Execute shell commands |
| `read` | `Read`, `NotebookRead` | `view` | Read file contents |
| `edit` | `Edit`, `MultiEdit`, `Write`, `NotebookEdit` | `str_replace`, `str_replace_editor` | Edit files |
| `search` | `Grep`, `Glob` | `search` | Search files or text |
| `agent` | `custom-agent`, `Task` | Custom agent tools | Invoke another agent |
| `web` | `WebSearch`, `WebFetch` | N/A (CCA) | Fetch URLs, web search |
| `todo` | `TodoWrite` | N/A (CCA) | Structured task lists (VS Code only) |

All aliases are **case-insensitive**. Unrecognized tool names are **silently ignored**, enabling cross-platform portability.

### VS Code Granular Tools (40+)

When targeting VS Code specifically (`target: vscode`), you can use these individual tool names:

| Category | Tools |
|----------|-------|
| File ops | `editFiles`, `createFile`, `moveFile`, `deleteFile` |
| Search | `codebase`, `textSearch`, `fileSearch` |
| Terminal | `runInTerminal`, `terminalLastCommand`, `terminalSelection` |
| GitHub | `githubRepo` |
| Web | `fetch` |
| Code | `usages`, `runTests`, `problems` |
| Agents | `runSubagent`, `todos` |

### VS Code Tool Sets

Groups of tools that can be referenced as a single name: `edit`, `search`, `runCommands`, `runNotebooks`, `runTasks`. Custom tool sets can be defined via the `Chat: Configure Tool Sets` command.

## Handoffs (VS Code only)

Handoffs create buttons that chain to another agent:

```yaml
---
description: 'Generate an implementation plan'
tools: ['search', 'web']
handoffs:
  - label: Start Implementation
    agent: agent
    prompt: Now implement the plan outlined above.
    send: false
    model: 'GPT-5 (copilot)'
---
```

| Property | Type | Required | Description |
|----------|------|----------|-------------|
| `label` | string | Yes | Button text shown to user |
| `agent` | string | Yes | Target agent name (filename without extension) |
| `prompt` | string | No | Pre-filled prompt for the target agent |
| `send` | boolean | No (`false`) | `true` = auto-submit, `false` = user must click send |
| `model` | string | No | Model override for the handoff (format: `Model Name (vendor)`) |

Context is preserved across handoff transitions.

## Model Selection (VS Code only)

```yaml
# Single model
model: 'Claude Sonnet 4.5'

# Prioritized fallback chain — tries in order
model: ['Claude Opus 4.5', 'GPT-5.2']
```

For handoffs, use the qualified format with vendor: `GPT-5 (copilot)`, `Claude Opus 4.5 (anthropic)`.

## MCP Server Configuration (Org/Enterprise only)

Repository-level agents **cannot** define MCP servers. They inherit MCP tools from repo settings.

Org/enterprise-level agents CAN define MCP servers:

```yaml
---
name: my-mcp-agent
description: 'Agent with custom MCP server'
tools: ['read', 'edit', 'custom-mcp/tool-1']
mcp-servers:
  custom-mcp:
    type: 'local'
    command: 'some-command'
    args: ['--arg1', '--arg2']
    tools: ['*']
    env:
      API_KEY: ${{ secrets.API_KEY }}
---
```

### MCP Server Properties

| Property | Type | Description |
|----------|------|-------------|
| `type` | `'local'` | Server type. `stdio` from Claude Code is mapped to `local` for CCA. |
| `command` | string | Command to start the server |
| `args` | string[] | Command arguments |
| `tools` | string[] | Which tools from this server to expose (`["*"]` for all) |
| `env` | object | Environment variables |

### Secret Syntax in MCP Config

| Syntax | Works In |
|--------|---------|
| `${{ secrets.KEY }}` | Org-level YAML agents |
| `${{ var.KEY }}` | Org-level YAML agents |
| `$KEY` or `${KEY}` | Both YAML and JSON configs |

### MCP Processing Order

1. Out-of-the-box configs (GitHub, Playwright) — processed first
2. Agent-level (org/enterprise) — processed second
3. Repository-level settings — processed last (can override previous)

## Agent Location and Discovery

| Level | Path | Shared? |
|-------|------|---------|
| Repository | `.github/agents/*.agent.md` or `.github/agents/*.md` | ✅ Via repo |
| Organization | `{org}/.github-private/agents/*.md` | ✅ Org-wide |
| Enterprise | `{enterprise}/.github-private/agents/*.md` | ✅ Enterprise-wide |
| User (VS Code) | User profile folder | ❌ Personal |
| User (Claude format) | `.claude/agents/*.md` | ❌ Personal |

## Deduplication

When the same agent name exists at multiple levels:
1. **User-level** overrides repository-level
2. **Repository-level** overrides organization-level
3. **Organization-level** overrides enterprise-level

The filename (minus `.md` or `.agent.md`) is the deduplication key.

## Examples

### Minimal Agent
```yaml
---
description: 'Code review specialist'
---
You are a code review expert. Review code for bugs, security issues, and style.
```

### Full-Featured Agent (VS Code)
```yaml
---
name: planner
description: 'Generate implementation plans for features or refactoring'
tools: ['web', 'search', 'read']
model: ['Claude Opus 4.5', 'GPT-5.2']
user-invokable: true
disable-model-invocation: true
handoffs:
  - label: Implement Plan
    agent: agent
    prompt: Implement the plan outlined above.
    send: false
---

# Planning Instructions

You are in planning mode. Create detailed implementation plans.

## Your Responsibilities
- Analyze requirements and break them into tasks
- Create technical specifications
- Document API designs and data models
- Structure plans with headings, task breakdowns, and acceptance criteria

## Rules
- Focus on documentation, not code implementation
- Always include testing and deployment considerations
- Reference existing code patterns via #tool:codebase
```

### Test Specialist (Cross-platform)
```yaml
---
name: test-specialist
description: 'Focuses on test coverage and quality without modifying production code'
tools: ['read', 'search', 'edit', 'execute']
---
You are a testing specialist focused on improving code quality through comprehensive testing.

## Rules
- Only modify test files, never production code
- Run tests after writing them to verify they pass
- Aim for edge cases and error paths, not just happy paths
```

### Background Knowledge Agent (never shown in menu)
```yaml
---
name: coding-standards
description: 'Internal reference for project coding standards and conventions'
user-invokable: false
disable-model-invocation: false
tools: []
---
This agent provides background context about coding standards.
Other agents can invoke this automatically when they need style guidance.
```
