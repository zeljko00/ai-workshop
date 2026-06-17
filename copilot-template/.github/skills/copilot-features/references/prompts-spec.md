# Reusable Prompts — Complete Specification

## Overview

Prompt files are task-specific templates that users invoke on-demand via `/command-name` in Copilot Chat. They define a complete workflow — which agent to use, which tools are available, which model to use, and the detailed instructions.

**Supported by:** VS Code ✅, JetBrains ✅ (public preview), Visual Studio ✅ — NOT CCA, CLI, Xcode, or Eclipse.

## File Format

```markdown
---
description: 'What this prompt does'
agent: 'agent'
tools: ['read', 'edit', 'search']
model: 'Claude Sonnet 4.5'
argument-hint: 'Describe the feature to implement'
---

Your prompt instructions in Markdown...
```

## YAML Frontmatter Properties

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `description` | string | — | What the prompt does. Shown in `/` menu. Recommended. |
| `name` | string | filename | Display name after typing `/` in chat. |
| `agent` | string | Current agent | Agent to use: `'ask'`, `'edit'`, `'agent'`, or **a custom agent name**. |
| `tools` | string[] | Agent defaults | Tools available during execution. Same aliases as agents. |
| `model` | string | Current model | AI model to use (e.g., `'Claude Sonnet 4.5'`, `'GPT-4o'`). |
| `argument-hint` | string | — | Hint text shown in chat input field after typing the slash command. |

### Agent Values

| Value | Behavior |
|-------|----------|
| `'ask'` | Ask mode — answers questions, no code changes |
| `'edit'` | Edit mode — modifies code in-place |
| `'agent'` | Agent mode — full autonomous capabilities |
| `'<custom-name>'` | Uses a custom agent from `.github/agents/` by filename (without `.agent.md`) |

**Important:** The `agent` field **can** specify a custom agent by name — this is an underused but powerful composition feature. For example, `agent: 'planner'` routes to `agents/planner.agent.md`.

**Note:** If `tools` is specified and the current agent is `ask` or `edit`, the agent automatically switches to `agent` mode.

## Prompt Body

The body is Markdown with the prompt instructions. It supports:

### Variable Substitution

| Category | Variable | Resolves To |
|----------|----------|------------|
| Workspace | `${workspaceFolder}` | Full path to workspace root |
| Workspace | `${workspaceFolderBasename}` | Workspace folder name only |
| Current file | `${file}` | Full path of active editor file |
| Current file | `${fileBasename}` | Filename only (e.g., `app.ts`) |
| Current file | `${fileBasenameNoExtension}` | Filename without extension (e.g., `app`) |
| Current file | `${fileDirname}` | Directory of active file |
| Selection | `${selection}` | Currently selected text in editor |
| Selection | `${selectedText}` | Alias for `${selection}` |
| User input | `${input:name}` | Prompts user for input with label "name" |
| User input | `${input:name:placeholder}` | Prompts user with a placeholder/default hint (2025 addition) |

When a variable references unavailable context (e.g., no file open, no selection), it resolves to an empty string. Design prompts to handle missing context gracefully.

### File References

Use relative Markdown links to include file context:

```markdown
Follow the conventions in [testing.md](../docs/testing.md).
Use the template at [component-template.tsx](../templates/component-template.tsx).
```

Referenced files are loaded into the prompt context at runtime.

### Tool References

Use `#tool:<tool-name>` to reference tools in the body:

```markdown
Search for existing patterns using #tool:search before creating new ones.
Fetch the latest API spec from #tool:fetch.
```

## How Prompts Are Invoked

1. **Slash command:** Type `/` in chat, then the prompt filename (without `.prompt.md`)
2. **Example:** `/generate-tests` invokes `generate-tests.prompt.md`
3. **With context:** `/generate-tests for the login page` — extra text is appended
4. **With argument-hint:** When `argument-hint` is set, the hint text appears in the input field after typing the command

## Prompt File Locations

| Location | Scope | Shared? |
|----------|-------|---------|
| `.github/prompts/` | Workspace | ✅ Via repo |
| User profile folder | All workspaces | ❌ Personal |

Additional prompt folders can be configured via VS Code settings.

## Examples

### Simple: Generate Unit Tests

```yaml
---
description: 'Generate unit tests for the current file'
agent: 'agent'
tools: ['search', 'read', 'edit']
argument-hint: 'Describe specific test scenarios or leave empty for full coverage'
---

Generate unit tests for [${fileBasename}](${file}).

- Place test file in: ${fileDirname}
- Name it: ${fileBasenameNoExtension}.test.ts
- Framework: ${input:framework:jest or vitest}
- Follow conventions in: [testing.md](../docs/testing.md)

If there is a selection, only generate tests for this code:
${selection}
```

### Medium: Security Review

```yaml
---
agent: 'ask'
model: 'Claude Sonnet 4.5'
description: 'Perform a REST API security review'
---

Perform a comprehensive security review of the selected code:

## Review Areas
1. **Input Validation** — sanitization, type checking
2. **Authentication** — proper auth implementation
3. **Authorization** — access control checks
4. **Data Exposure** — sensitive data leaks
5. **Injection** — SQL, XSS, command injection
6. **Dependencies** — known vulnerabilities

## Output Format
For each finding:
- **Issue:** Description
- **Severity:** Critical / High / Medium / Low
- **Location:** File and line
- **Fix:** Specific recommendation with code example

Selected code: ${selection}
```

### Advanced: Create Architectural Decision Record

```yaml
---
description: 'Create an ADR for a technical decision'
agent: 'agent'
tools: ['read', 'edit', 'search']
argument-hint: 'Describe the technical decision'
---

Create an Architectural Decision Record (ADR).

Decision topic: ${input:topic:Describe the technical decision}

## Template
Create file `docs/adr/adr-XXXX.md` with:

# ADR-XXXX: ${input:topic}

## Status
Proposed

## Context
[Search the codebase for related patterns and existing decisions]

## Decision
[Based on the topic, propose a clear decision]

## Consequences
### Positive
- [Benefits]

### Negative
- [Tradeoffs]

## Alternatives Considered
- [At least 2 alternatives with pros/cons]

## Steps
1. Search existing ADRs in `docs/adr/` to determine next number
2. Search codebase for context related to the decision topic
3. Create the ADR file with the template above
4. Update the ADR index if one exists
```

### Routing to a Custom Agent

```yaml
---
description: 'Plan a feature using the planner agent'
agent: 'planner'
tools: ['read', 'search', 'web']
argument-hint: 'Describe the feature to plan'
---

Create a detailed implementation plan for: ${input:feature:Feature description}

Consider the current project structure in [${workspaceFolderBasename}](${workspaceFolder}).
```

### Memory Pattern: Save Context

This pattern uses a prompt to write to an instructions file, creating persistent "memory":

```yaml
---
agent: 'agent'
tools: ['read', 'edit']
description: 'Save something to agent memory'
---

The user is asking you to save something to your memory.
Your "memory" is a special instruction file at
`.github/instructions/memory.instructions.md`.

1. Read the current contents of that file
2. Add the new information under an appropriate heading
3. Maintain the existing `applyTo: '**'` frontmatter
4. Keep entries concise and factual
```

## Best Practices

### Structure
- Start with a clear goal statement
- Include validation steps / success criteria
- Provide output format expectations
- Embed examples or templates when helpful
- Link to reference docs rather than duplicating them
- Use `argument-hint` to guide users on what input to provide

### Tool Selection
- Use **least privilege** — only enable tools the prompt needs
- `['read']` for analysis-only prompts
- `['read', 'edit']` for modification prompts
- `['read', 'edit', 'search']` for prompts that need to find code first
- `['read', 'edit', 'search', 'execute']` for prompts that need to run commands

### Naming
- Use descriptive, action-oriented names: `generate-tests`, `review-security`, `create-adr`
- The filename IS the slash command, so keep it short but clear
- Use hyphens, not underscores or camelCase
