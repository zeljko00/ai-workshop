---
name: copilot-features
description: 'Complete reference for all GitHub Copilot customization primitives — agents, instructions, prompts, skills, hooks. Contains YAML schemas, tool aliases, file conventions, platform compatibility, and best practices for building new abstractions.'
---

# GitHub Copilot Features — Complete Reference

This skill provides the authoritative specification for every customization primitive available in the `.github/` folder. Use this as your primary reference when creating or editing Copilot configuration files.

For detailed specifications of each primitive type, see the `references/` folder:
- `references/agents-spec.md` — Agents
- `references/instructions-spec.md` — Instructions
- `references/prompts-spec.md` — Prompts
- `references/skills-spec.md` — Skills
- `references/hooks-spec.md` — Hooks

---

## Quick-Reference: All Primitives at a Glance

| Primitive | File Pattern | Location | Always Active? | Frontmatter Required? |
|-----------|-------------|----------|---------------|----------------------|
| Repo-wide instructions | `copilot-instructions.md` | `.github/` | ✅ Yes | ❌ No frontmatter |
| Path-specific instructions | `*.instructions.md` | `.github/instructions/` | ✅ When glob matches | ✅ `applyTo` required |
| Custom agents | `*.agent.md` or `*.md` | `.github/agents/` | ❌ On demand (`@name`) | ✅ `description` required |
| Reusable prompts | `*.prompt.md` | `.github/prompts/` | ❌ On demand (`/name`) | Optional but recommended |
| Agent skills | `SKILL.md` in named dir | `.github/skills/<n>/` | ⚡ Auto-loaded when relevant | ✅ `name` + `description` |
| Hooks | Any `*.json` file | `.github/hooks/` | ✅ On matching events | N/A (JSON config) |

---

## Platform Compatibility Matrix

| Feature | VS Code | CCA (GitHub.com) | Copilot CLI | JetBrains | Visual Studio | Xcode | Eclipse |
|---------|---------|-------------------|-------------|-----------|---------------|-------|---------|
| `copilot-instructions.md` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `*.instructions.md` | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ |
| `*.agent.md` | ✅ GA | ✅ GA | ✅ | ✅ Preview | ✅ | ✅ Preview | ✅ Preview |
| Agent `model`/`handoffs`/`argument-hint` | ✅ | ❌ (ignored) | ❌ | Partial | Partial | ❌ | ❌ |
| Agent `mcp-servers` (inline) | ✅ | ✅ (org only) | ❌ | ❌ | ❌ | ❌ | ❌ |
| `*.prompt.md` | ✅ | ❌ | ❌ | ✅ Preview | ✅ | ❌ | ❌ |
| `SKILL.md` skills | ✅ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Hooks (CCA format, 6 events) | ✅ (auto-converted) | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |
| Hooks (VS Code format, 8 events) | ✅ Preview | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `AGENTS.md` (root) | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ❌ |
| `AGENTS.md` (nested) | ✅ (experimental) | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ |

---

## Tool Aliases Reference (for agents and prompts)

These aliases can be used in the `tools` array. All are **case-insensitive**. Unrecognized tool names are **silently ignored**, enabling cross-platform portability.

### 7 Cross-Platform Tool Aliases

These form a portable abstraction layer that works across VS Code, CCA, and CLI. Each alias maps to entirely different underlying tools per environment.

| Alias | Compatible Aliases | CCA Mapping | Purpose |
|-------|-------------------|-------------|---------|
| `execute` | `shell`, `Bash`, `powershell` | `bash` or `powershell` | Execute shell commands |
| `read` | `Read`, `NotebookRead` | `view` | Read file contents |
| `edit` | `Edit`, `MultiEdit`, `Write`, `NotebookEdit` | `str_replace`, `str_replace_editor` | Edit files |
| `search` | `Grep`, `Glob` | `search` | Search files or text |
| `agent` | `custom-agent`, `Task` | Custom agent tools | Invoke another agent |
| `web` | `WebSearch`, `WebFetch` | N/A (CCA) | Fetch URLs, web search |
| `todo` | `TodoWrite` | N/A (CCA) | Structured task lists (VS Code only) |

**Special values:**
- `["*"]` — Enable ALL tools (includes all built-in + all MCP tools)
- `[]` (empty array) — Disable ALL tools

### VS Code Granular Built-in Tools

VS Code exposes 40+ individual tools beyond the aliases. These only work when `target: vscode` or when the agent is VS Code-only:

| Category | Tool Names |
|----------|-----------|
| File operations | `editFiles`, `createFile`, `moveFile`, `deleteFile` |
| Search | `codebase`, `textSearch`, `fileSearch` |
| Terminal | `runInTerminal`, `terminalLastCommand`, `terminalSelection` |
| GitHub | `githubRepo` |
| Web | `fetch` |
| Code intelligence | `usages`, `runTests`, `problems` |
| Agent management | `runSubagent`, `todos` |

VS Code also supports **tool sets** (groups): `edit`, `search`, `runCommands`, `runNotebooks`, `runTasks`. Custom tool sets can be defined via `.jsonc` files using the `Chat: Configure Tool Sets` command.

### Built-in MCP Servers (CCA)

| Server | Reference Syntax | Scope |
|--------|-----------------|-------|
| `github` | `github/*` or `github/<tool>` | Read-only access to source repo |
| `playwright` | `playwright/*` | Localhost browser automation only |

Example: `tools: ['read', 'edit', 'github/create_issue', 'playwright/screenshot']`

---

## File Naming Conventions

All filenames MUST be:
- **Lowercase**
- **Words separated by hyphens** (not underscores or camelCase)
- **Descriptive** of the content's purpose

Examples:
- ✅ `python-standards.instructions.md`
- ✅ `code-reviewer.agent.md`
- ✅ `generate-unit-tests.prompt.md`
- ❌ `PythonStandards.instructions.md`
- ❌ `code_reviewer.agent.md`

---

## Priority / Override Order

When naming conflicts exist:

1. **User-level** config overrides repository-level
2. **Repository-level** overrides organization-level
3. **Organization-level** overrides enterprise-level

For MCP servers specifically:
1. Out-of-the-box MCP (GitHub, Playwright) — processed first
2. Custom agent MCP config (org/enterprise only) — processed second
3. Repository-level MCP config — processed last (can override previous)

For instructions:
- Both `copilot-instructions.md` AND matching `*.instructions.md` are applied together
- They are **additive**, not conflicting
- When conflicts exist, resolution is non-deterministic

---

## copilot-instructions.md — The Foundation

This is the single most important file. It's **always included** in every Copilot interaction for this repository.

**Location:** `.github/copilot-instructions.md`
**Format:** Plain Markdown (no YAML frontmatter needed)
**Max recommended length:** ~1,000 lines
**Supported by:** All platforms (VS Code, CCA, CLI, JetBrains, Visual Studio, Xcode, Eclipse)

### What to Include

- Project architecture overview
- Tech stack and framework versions
- Build, test, and deploy commands (with exact syntax)
- Coding conventions and style rules
- File/folder structure explanation
- Common errors and workarounds
- Security and compliance requirements
- What the agent should trust vs. explore

### Best Practices

- Write in imperative mood ("Use TypeScript for all new files")
- Be specific about commands: include exact CLI invocations
- Document known pitfalls and how to work around them
- Tell the agent to trust the instructions rather than exploring
- Keep it focused — detailed but not bloated
- Use headings to organize by topic

### Auto-Generation

In VS Code, you can auto-generate this file:
- Chat command: `/init`
- Menu: Configure Chat > Generate Chat Instructions

---

## Complete Directory Structure

```
.github/
├── copilot-instructions.md           # Always-on repo-wide instructions
│
├── instructions/                      # Path-specific instructions
│   ├── python.instructions.md         # applyTo: "**/*.py"
│   ├── typescript.instructions.md     # applyTo: "**/*.ts"
│   └── safety-critical.instructions.md # applyTo: "**/safety/**"
│
├── agents/                            # Custom agents
│   ├── code-reviewer.agent.md
│   ├── test-writer.agent.md
│   └── planner.agent.md
│
├── prompts/                           # Reusable prompts
│   ├── generate-tests.prompt.md
│   ├── review-pr.prompt.md
│   └── create-docs.prompt.md
│
├── skills/                            # Agent skills
│   ├── iso-compliance/
│   │   ├── SKILL.md
│   │   ├── references/
│   │   └── scripts/
│   └── project-onboarding/
│       └── SKILL.md
│
├── hooks/                             # Event hooks (any *.json filename works)
│   ├── security-hooks.json
│   ├── logging-hooks.json
│   └── scripts/
│       ├── security-guard.sh
│       └── log-session.sh
│
└── workflows/
    └── copilot-setup-steps.yml        # CCA environment setup
```

---

## AGENTS.md and Compatibility Files

VS Code and CLI also detect these convention files:

| File | Location | Detection Setting | Cross-Tool Compatible |
|------|----------|------------------|-----------------------|
| `AGENTS.md` | Root or any subfolder | `chat.useAgentsMdFile` (root), `chat.useNestedAgentsMdFiles` (nested) | ✅ OpenAI standard |
| `CLAUDE.md` | Root or `.claude/CLAUDE.md` | `chat.useClaudeMdFile` | ✅ Claude Code |
| `GEMINI.md` | Root only | — | ✅ Gemini |
| `CLAUDE.local.md` | Root | — | ❌ Not committed |

All coexist with `copilot-instructions.md` — contents are combined additively.

Nested `AGENTS.md` files apply to their folder's contents, making them ideal for monorepo setups with different standards per package. **Note:** VS Code had a bug (issue #271489) where only root-level files were read; the CCA follows the nested spec correctly.

---

## copilot-setup-steps.yml

Configures the CCA's development environment. Located at `.github/workflows/copilot-setup-steps.yml`.

```yaml
name: "Copilot Setup Steps"
on:
  push:
    paths: [.github/workflows/copilot-setup-steps.yml]
jobs:
  copilot-setup-steps:        # Job name MUST be exactly this
    runs-on: ubuntu-latest     # Ubuntu x64 only
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@v5
      - run: npm ci
```

The job **must** be named `copilot-setup-steps` or Copilot will not discover it. Only Ubuntu x64 runners are supported. Secrets come from the "copilot" environment in repository settings.

---

## Secrets and Environment Variables in MCP Config

For org/enterprise-level agents with MCP servers, use these syntax patterns:

| Syntax | Context |
|--------|---------|
| `$VARNAME` or `${VARNAME}` | Both YAML and JSON configs |
| `${{ secrets.API_KEY }}` | GitHub Actions style (YAML agents only) |
| `${{ var.CONFIG_VALUE }}` | Variable reference (YAML agents only) |

Secrets must be configured in the `copilot` environment in the repository settings.

---

## Additional Resources

- [awesome-copilot](https://github.com/github/awesome-copilot) — Community examples and meta-instructions
- [Custom agents configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [Agent Skills](https://code.visualstudio.com/docs/copilot/customization/agent-skills) — VS Code docs
- [About Agent Skills](https://docs.github.com/en/copilot/concepts/agents/about-agent-skills) — GitHub docs
- [Custom instructions](https://code.visualstudio.com/docs/copilot/customization/custom-instructions)
- [Prompt files](https://code.visualstudio.com/docs/copilot/customization/prompt-files)
- [Hooks configuration](https://docs.github.com/en/copilot/reference/hooks-configuration)
- [VS Code hooks](https://code.visualstudio.com/docs/copilot/customization/hooks)
- [Custom agents in VS Code](https://code.visualstudio.com/docs/copilot/customization/custom-agents)
- [Agent tools in VS Code](https://code.visualstudio.com/docs/copilot/agents/agent-tools)
