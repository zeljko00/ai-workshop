# .github/ — GitHub Copilot Configuration Template

A complete starter template for [GitHub Copilot](https://docs.github.com/en/copilot) customization.
Every configuration primitive is demonstrated with working examples.

**Self-bootstrapping:** The included `@copilot-expert` agent + `copilot-features` knowledge skill
let you create any new Copilot configuration from scratch — agents, instructions, prompts, skills,
hooks, and MCP servers — without leaving your editor.

---

## How to Use

### 1. Copy into your project

```bash
# Copy the .github folder (instructions, agents, prompts, skills, hooks, workflows)
cp -r .github/ /path/to/your-project/.github/

# Copy MCP server config for VS Code users
cp -r .vscode/ /path/to/your-project/.vscode/

# Copilot CLI users: install the MCP config under your home dir
cp copilot-cli.mcp-config.json ~/.copilot/mcp-config.json
```

### 2. Customize for your project

```bash
cd /path/to/your-project

# Edit instructions with your project's context
$EDITOR .github/copilot-instructions.md

# Edit MCP servers — enable what you need
$EDITOR .vscode/mcp.json

# Delete examples you don't need
rm .github/agents/debug.agent.md    # if you don't need the debug agent
rm .github/hooks/session-logger.json # if you don't need audit logging
# ... keep what's useful, remove the rest
```

### 3. Start using it

```bash
# In VS Code: open Copilot Chat
# @copilot-expert to create new agents, prompts, etc.
# @reviewer for code review
# /test, /commit, /explain, /review-pr to use example prompts

# In Copilot CLI:
copilot
# @copilot-expert to create new configs
# /review to review changes
# /init to regenerate instructions
```

### Cherry-picking individual features

Each feature is self-contained. Copy only what you need:

```bash
# Just want the review agent?
cp .github/agents/reviewer.agent.md /your-project/.github/agents/

# Just want the security hook?
cp .github/hooks/security.json /your-project/.github/hooks/
cp .github/hooks/scripts/security-guard.sh /your-project/.github/hooks/scripts/

# Just want the expert agent for bootstrapping?
cp .github/agents/copilot-expert.agent.md /your-project/.github/agents/
cp -r .github/skills/copilot-features/ /your-project/.github/skills/
```

---

## What's Inside

```
.github/
├── README.md                                ← You are here
├── copilot-instructions.md                  # Always-on project context (generic template)
│
├── instructions/                            # Path-specific rules
│   └── python.instructions.md               #   Rules for **/*.py files
│
├── agents/                                  # Custom AI personas
│   ├── reviewer.agent.md                    #   @reviewer — read-only code reviewer
│   ├── docs.agent.md                        #   @docs — documentation writer
│   ├── debug.agent.md                       #   @debug — investigation specialist
│   ├── security.agent.md                    #   @security — security auditor
│   └── copilot-expert.agent.md              #   @copilot-expert — creates configs (see below)
│
├── prompts/                                 # /slash-command templates
│   ├── test.prompt.md                       #   /test — generate tests
│   ├── review-pr.prompt.md                  #   /review-pr — review branch vs main
│   ├── explain.prompt.md                    #   /explain — explain code for newcomers
│   └── commit.prompt.md                     #   /commit — conventional commit message
│
├── skills/                                  # Bundled knowledge packages
│   ├── git-conventions/                     #   Git workflow (with references + scripts)
│   │   ├── SKILL.md
│   │   ├── references/commit-format.md
│   │   └── scripts/check-branch-name.sh
│   └── copilot-features/                    #   ⭐ Complete Copilot reference (see below)
│       ├── SKILL.md
│       └── references/
│           ├── agents-spec.md
│           ├── instructions-spec.md
│           ├── prompts-spec.md
│           ├── skills-spec.md
│           └── hooks-spec.md
│
├── hooks/                                   # Lifecycle event hooks
│   ├── security.json                        #   Block dangerous commands (preToolUse)
│   ├── auto-format.json                     #   Format files after edits (postToolUse)
│   ├── session-logger.json                  #   Log activity for auditing
│   └── scripts/
│       ├── security-guard.sh
│       ├── auto-format.sh
│       ├── session-logger.sh
│       └── tool-logger.sh
│
└── workflows/
    └── copilot-setup-steps.yml              # CCA environment setup (Coding Agent only)

.vscode/
└── mcp.json                                 # MCP server config — VS Code Copilot Chat

copilot-cli.mcp-config.json                  # MCP server config — Copilot CLI (~/.copilot/)
.gitignore                                   # Ignores audit logs
```

---

## Feature Overview

### 1. Instructions — Always-On Context

**`.github/copilot-instructions.md`** is injected into every Copilot interaction.
It's the single most important file — teach Copilot about your tech stack, conventions, and commands.

**`.github/instructions/*.instructions.md`** adds path-specific rules using `applyTo` globs.
Example: Python-only conventions that activate when editing `**/*.py` files.

**`AGENTS.md`** at the project root provides additional context recognized by both CLI and
VS Code — the [opencode-template](../../opencode-template/AGENTS.md) ships a fillable
starter you can drop in.

### 2. Agents — Specialized Personas

Custom AI personas with specific expertise, tools, and constraints.

| Agent | Role | Tools | Key Constraint |
|-------|------|-------|---------------|
| `@reviewer` | Code review | read, search | Cannot modify files |
| `@docs` | Documentation | read, search, edit | Can only edit markdown |
| `@debug` | Bug investigation | read, search, execute | Cannot modify code |
| `@security` | Security audit | read, search, execute | Cannot modify files |
| `@copilot-expert` | Config builder | read, edit, search, execute | Creates .github/ configs |

Invoke with `@agent-name` in chat or via `/agent` command in CLI.

### 3. Prompts — Reusable Task Templates

Slash commands that invoke specific workflows:

| Command | What It Does | Routes To |
|---------|-------------|-----------|
| `/test` | Generate tests for current file | Default agent |
| `/review-pr` | Review branch changes vs main | `@reviewer` |
| `/explain` | Explain code for newcomers | Ask mode |
| `/commit` | Generate conventional commit message | Ask mode |

Prompts support VS Code variables (`${file}`, `${selection}`), user input (`${input:name}`),
and agent routing (`agent: 'reviewer'`).

### 4. Skills — On-Demand Knowledge

Bundled knowledge packages with instructions, scripts, and reference data.
Loaded automatically when relevant (progressive 3-level loading) or via `/skill-name`.

| Skill | Triggers On | Contains |
|-------|------------|----------|
| `git-conventions` | Commits, branches, releases | Commit spec, branch validator script |
| `copilot-features` ⭐ | Creating Copilot configs | Full specs for all 6 primitive types |

### 5. Hooks — Lifecycle Guards

Shell commands that run at key moments in the agent's workflow.

| Hook | Event | Purpose |
|------|-------|---------|
| `security.json` | `preToolUse` | Block dangerous shell commands |
| `auto-format.json` | `postToolUse` | Run prettier on edited files |
| `session-logger.json` | `sessionStart` + `preToolUse` | Log agent activity to CSV |

Hooks use CCA format (lowerCamelCase events) which VS Code auto-converts.
6 events for CCA/CLI, 8 for VS Code (3 exclusive: `PreCompact`, `SubagentStart`, `SubagentStop`).

### 6. MCP Servers — External Integrations

This template ships two MCP configs, both pre-wired to the
[TTIntelligence MCP gateway](https://ttintelligence.tttech.com:8001/api/mcp-gateway):

| File | Surface | Copy to |
|------|---------|---------|
| [`.vscode/mcp.json`](../.vscode/mcp.json) | VS Code Copilot Chat | `.vscode/mcp.json` in your repo (shared with the team) |
| [`copilot-cli.mcp-config.json`](../copilot-cli.mcp-config.json) | Copilot CLI | `~/.copilot/mcp-config.json` (personal) |
| _Repo Settings → Copilot → Coding agent_ | Coding Agent (GitHub.com) | Configured manually in repo settings |

The gateway gives you every in-house MCP server in one endpoint (Fusion Safety, PTC,
Parasoft, Atlassian, Bitbucket, …) with OAuth via Entra — no per-machine `uv run` paths
to maintain. Browse / request access in the
[agent marketplace](https://ttintelligence.tttech.com/agent-marketplace).

Need an additional server (community, in-development, desktop-only)? Add it alongside
`ttcdev-mcp-gateway`. The [MCP Servers Registry](https://github.com/modelcontextprotocol/servers)
has community examples.

---

## The @copilot-expert Agent

### What It Does

The `@copilot-expert` agent creates any Copilot customization primitive autonomously.
It loads the `copilot-features` skill for complete format specifications before creating files.

### How It Works

1. Invoke `@copilot-expert` with your request
2. Agent loads the `copilot-features` skill + relevant reference spec
3. Agent creates file(s) in the correct location with proper frontmatter
4. Agent explains what was created and how to use it

### Examples

```
@copilot-expert Create a test-writer agent that can only edit test files
@copilot-expert Add a prompt that scaffolds a new React component
@copilot-expert Create a skill for our API documentation standards
@copilot-expert Add a hook that runs ESLint before file edits
@copilot-expert What's the correct frontmatter for path-specific instructions?
```

### Knowledge Skill: copilot-features

The `copilot-features` skill contains the complete specification for all Copilot primitives,
organized as a main `SKILL.md` with 5 detailed reference files:

| Reference | Content |
|-----------|---------|
| `agents-spec.md` | Full YAML schema, tool aliases, handoffs, MCP config, invocation matrix |
| `instructions-spec.md` | copilot-instructions.md format, applyTo patterns, priority order, AGENTS.md compat |
| `prompts-spec.md` | Prompt frontmatter, all variables (${file}, ${selection}, ${input:name}), agent routing |
| `skills-spec.md` | SKILL.md format, progressive 3-level loading, asset bundling, invocation control |
| `hooks-spec.md` | Two-schema system (CCA vs VS Code), all events, JSON I/O, exit codes, script patterns |

The agent uses markdown links to load these references on-demand, keeping context efficient.

---

## Platform Compatibility

| Feature | VS Code | CCA (GitHub.com) | CLI | JetBrains | Visual Studio |
|---------|---------|-------------------|-----|-----------|---------------|
| `copilot-instructions.md` | ✅ | ✅ | ✅ | ✅ | ✅ |
| `*.instructions.md` | ✅ | ✅ | ✅ | ✅ | ✅ |
| `*.agent.md` | ✅ | ✅ | ✅ | ✅ Preview | ✅ |
| `*.prompt.md` | ✅ | ❌ | ❌ | ✅ Preview | ✅ |
| `SKILL.md` skills | ✅ | ✅ | ✅ | ❌ | ❌ |
| Hooks (CCA format) | ✅ | ✅ | ✅ | ❌ | ❌ |
| `AGENTS.md` | ✅ | ✅ | ✅ | ✅ | ✅ |
| Agent `model`/`handoffs` | ✅ | ❌ | ❌ | Partial | Partial |

**Key takeaway:** Instructions, agents, and AGENTS.md work everywhere.
Prompts are VS Code + JetBrains + Visual Studio. Skills and hooks are VS Code + CCA + CLI.

---

## Quick Reference: All Primitives

| Primitive | File Pattern | Location | Always Active? |
|-----------|-------------|----------|---------------|
| Repo-wide instructions | `copilot-instructions.md` | `.github/` | ✅ Yes |
| Path-specific instructions | `*.instructions.md` | `.github/instructions/` | ✅ When glob matches |
| Custom agents | `*.agent.md` | `.github/agents/` | ❌ On demand (`@name`) |
| Reusable prompts | `*.prompt.md` | `.github/prompts/` | ❌ On demand (`/name`) |
| Agent skills | `SKILL.md` in named dir | `.github/skills/<n>/` | ⚡ Auto-loaded when relevant |
| Hooks | `*.json` | `.github/hooks/` | ✅ On matching events |
| MCP servers | `mcp.json` | `.vscode/` | ✅ Always available |
| CCA environment | `copilot-setup-steps.yml` | `.github/workflows/` | ✅ On CCA sessions |

---

## Resources

- [Customization Cheat Sheet](https://docs.github.com/en/copilot/reference/customization-cheat-sheet)
- [Custom agents configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [Agent Skills](https://code.visualstudio.com/docs/copilot/customization/agent-skills)
- [Custom instructions](https://code.visualstudio.com/docs/copilot/customization/custom-instructions)
- [Prompt files](https://code.visualstudio.com/docs/copilot/customization/prompt-files)
- [Hooks configuration](https://docs.github.com/en/copilot/reference/hooks-configuration)
- [MCP servers in VS Code](https://code.visualstudio.com/docs/copilot/customization/mcp-servers)
- [Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli)
- [awesome-copilot](https://github.com/github/awesome-copilot) — Community prompts, agents, skills
