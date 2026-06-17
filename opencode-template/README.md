# opencode-template — OpenCode Configuration Template

A starter template for [OpenCode](https://opencode.ai), the open-source AI coding agent
for the terminal. Every customization primitive is demonstrated with a working example.

> **New to OpenCode + GitHub Copilot?** Read [`CONFIG-REFERENCE.md`](CONFIG-REFERENCE.md) first
> — a complete walkthrough of every `opencode.json` key with the Copilot-only path called out
> at every step. Hand it to colleagues who just want it to work in 10 minutes.

**Project context lives in `AGENTS.md`** at the project root — OpenCode reads it
automatically, no wiring in `opencode.json` required. (This template ships an
`AGENTS.md` you can copy and fill in; the older `.opencode/instructions.md`
+ `"instructions": [...]` workaround is no longer needed.)

**Self-bootstrapping:** the included `@opencode-expert` agent + 9 knowledge skills let
you create any new OpenCode primitive — agents, commands, skills, plugins, tools,
modes, themes, MCP servers — without leaving the terminal.

---

## How to Use

This template mirrors the **exact** layout OpenCode expects in a project:

```
opencode-template/
├── AGENTS.md            ← project root
├── opencode.json        ← project root
└── .opencode/           ← whole folder lands at project root
    ├── package.json
    ├── agents/
    ├── commands/
    ├── modes/
    ├── plugins/
    ├── skills/
    ├── themes/
    └── tools/
```

### 1. Copy into your project — three things

```bash
TPL=/path/to/awesome-copilot/opencode-template
DST=/path/to/your-project

cp    "$TPL/AGENTS.md"     "$DST/"
cp    "$TPL/opencode.json" "$DST/"
cp -r "$TPL/.opencode"     "$DST/"
```

Or all in one go:

```bash
cp -r /path/to/awesome-copilot/opencode-template/{AGENTS.md,opencode.json,.opencode} \
      /path/to/your-project/
```

### 2. Customize for your project

```bash
cd /path/to/your-project

# Fill in project context — tech stack, build commands, conventions, pitfalls
$EDITOR AGENTS.md

# Set model, provider, permissions, MCP servers
$EDITOR opencode.json

# Delete what you don't need
rm .opencode/agents/review.md           # if you don't want a review agent
rm .opencode/tools/math.ts              # if you don't need the math example
# …keep what's useful, remove the rest
```

### 3. Start using it

```bash
opencode                           # Launch OpenCode
# Type @opencode-expert to create new agents, commands, etc.
# Type /test, /commit, /explain, /review-pr to use example commands
# Press Tab to switch modes (Build → Plan → Refactor → Quick)
# Type /theme and pick "nord" to try the custom theme
```

### What goes where

| File | Location | Required |
|------|----------|---------|
| `opencode.json` | **Project root** | Yes — OpenCode won't find it inside `.opencode/` |
| `AGENTS.md` | **Project root** | Recommended — auto-loaded as system context |
| Everything else | `.opencode/` subdirectories | No — pick what you need |

> The `instructions:` field in `opencode.json` is only needed if you want to
> load *additional* files (e.g. `.opencode/domain/*.md`) or remote URLs on top
> of `AGENTS.md`.

### Example `opencode.json`

```jsonc
{
  "$schema": "https://opencode.ai/config.json",

  // ── Model ────────────────────────────────────────────────────────────
  // Run `opencode models` to list all available provider/model combos.
  "model": "anthropic/claude-sonnet-4-20250514",

  // ── Permissions ──────────────────────────────────────────────────────
  // "allow"  → execute silently
  // "ask"    → prompt the user each time
  // "deny"   → block the action
  // Glob patterns are matched top-to-bottom; first match wins.
  "permission": {
    "edit": "ask",
    "bash": {
      "*":                  "ask",

      // Version control – always safe to run
      "git status":         "allow",
      "git log *":          "allow",
      "git diff *":         "allow",
      "git add *":          "allow",
      "git commit *":       "allow",
      "git push *":         "ask",

      // Read-only filesystem exploration
      "ls *":               "allow",
      "cat *":              "allow",
      "find *":             "allow",
      "grep *":             "allow",
      "head *":             "allow",
      "tail *":             "allow",

      // Safe test / lint runners
      "npm test*":          "allow",
      "npm run lint*":      "allow",
      "npm run build*":     "ask",
      "pytest *":           "allow",

      // Block anything destructive
      "rm -rf *":           "deny",
      "sudo *":             "deny"
    }
  },

  // ── MCP Servers ──────────────────────────────────────────────────────
  // Prefer the TTIntelligence gateway over hand-rolled stdio setups.
  "mcp": {

    // TTIntelligence MCP gateway — every in-house MCP server, one endpoint.
    "ttcdev-mcp-gateway": {
      "type": "remote",
      "url": "https://ttintelligence.tttech.com:8001/api/mcp-gateway",
      "enabled": true
    },

    // Disabled example — local dev MCP server you're working on.
    "local-dev-server": {
      "type": "local",
      "command": ["uv", "run", "python", "-m", "my_mcp_server.main"],
      "enabled": false,
      "environment": { "DB_URL": "postgresql://localhost/devdb" }
    }
  }
}
```

This template ships a ready-to-use [`opencode.json`](opencode.json) with the gateway wired in.
For a fuller MCP reference (stdio/sse/http transports, npx/uvx/docker patterns,
auth headers), see the [root README](../README.md#mcp-setup--quick-reference) and the OpenCode docs.

### Cherry-picking individual features

Each feature is self-contained. Copy only what you need:

```bash
# Just want the review agent?
cp .opencode/agents/review.md /your-project/.opencode/agents/

# Just want the security plugin?
cp .opencode/plugins/security-guard.ts /your-project/.opencode/plugins/
# (also needs @opencode-ai/plugin in .opencode/package.json)

# Just want the expert agent for bootstrapping?
cp    .opencode/agents/opencode-expert.md /your-project/.opencode/agents/
cp -r .opencode/skills/opencode-*        /your-project/.opencode/skills/
```

---

## What's Inside

```
opencode-template/
├── README.md                              # ← You are here
├── CONFIG-REFERENCE.md                    # Full opencode.json walkthrough (Copilot-first)
├── AGENTS.md                              # → drop at project root (auto-loaded as context)
├── opencode.json                          # → drop at project root (gateway pre-wired)
│
└── .opencode/                             # → drop the whole folder at project root
    ├── package.json                       # npm deps for plugins/tools
    │
    ├── agents/                            # Custom AI personas
    │   ├── review.md                      #   @review — read-only code reviewer
    │   ├── docs.md                        #   @docs — documentation writer
    │   ├── debug.md                       #   @debug — investigation specialist
    │   ├── security.md                    #   @security — security auditor
    │   └── opencode-expert.md             #   @opencode-expert — creates configs (see below)
    │
    ├── commands/                          # /slash-command templates
    │   ├── test.md                        #   /test — generate tests
    │   ├── review-pr.md                   #   /review-pr — review branch vs main
    │   ├── explain.md                     #   /explain — explain code for newcomers
    │   └── commit.md                      #   /commit — conventional commit message
    │
    ├── skills/                            # Bundled knowledge packages
    │   ├── git-conventions/               #   Git workflow skill (with references + scripts)
    │   ├── opencode-agents/               #   ⭐ How to create agents
    │   ├── opencode-commands/             #   ⭐ How to create commands
    │   ├── opencode-skills/               #   ⭐ How to create skills
    │   ├── opencode-plugins/              #   ⭐ How to create plugins
    │   ├── opencode-tools/                #   ⭐ How to create custom tools
    │   ├── opencode-modes/                #   ⭐ How to create modes
    │   ├── opencode-themes/               #   ⭐ How to create themes
    │   ├── opencode-mcp/                  #   ⭐ How to configure MCP servers
    │   └── opencode-config/               #   ⭐ How to configure opencode.json
    │
    ├── plugins/                           # Lifecycle hooks (TypeScript/JS)
    │   ├── security-guard.ts              #   Blocks dangerous commands (tool.execute.before)
    │   ├── session-logger.ts              #   Tracks session events (event + tool.execute.after)
    │   └── auto-format.js                 #   Formats files after edits (tool.execute.after)
    │
    ├── tools/                             # Custom tool definitions
    │   ├── project-info.ts                #   Single-export: reads package.json metadata
    │   └── math.ts                        #   Multi-export: math_add + math_multiply
    │
    ├── modes/                             # Switchable behavior profiles
    │   ├── refactor.md                    #   Refactoring (no behavior changes allowed)
    │   └── quick.md                       #   Fast mode (cheap model, 10 steps max)
    │
    └── themes/                            # TUI color schemes
        └── nord.json                      # Full Nord theme (50+ color keys)
```

---

## Feature Overview

### Project Context (`AGENTS.md`)

Always-on context that teaches OpenCode about your project — tech stack, build commands,
conventions, structure, pitfalls. Auto-loaded into every conversation. Edit this first.

Same file is also recognized by Claude Code and most other modern agentic CLIs, so a
single source-of-truth covers the whole team's tooling. (If you prefer a different
filename or want to compose from multiple files, set `"instructions": [...]` in
`opencode.json` — globs and URLs are supported.)

---

### Agents (`agents/*.md`)

Specialized AI personas with specific tools, permissions, and prompts. Each `.md` file
has YAML frontmatter (model, temperature, tools, permissions) and a Markdown body (system prompt).

Two types: **primary** (Tab-switchable) and **subagent** (`@name` invocation).

**Included examples:**

| Agent | What It Does | Key Feature |
|-------|-------------|-------------|
| `@review` | Code review | Read-only: write/edit/bash disabled |
| `@docs` | Documentation | Can only edit `.md`/`.mdx` files |
| `@debug` | Debugging | Reads and runs tests, can't modify code |
| `@security` | Security audit | Runs `npm audit`, greps for secrets, no edits |
| `@opencode-expert` | Config builder | Creates any OpenCode primitive (see below) |

---

### Commands (`commands/*.md`)

Reusable prompt templates invoked with `/command-name`. Support dynamic content:
`$ARGUMENTS` (user input), `!command` (shell output injection), `@filename` (file inclusion).

| Command | What It Does | Dynamic Content |
|---------|-------------|----------------|
| `/test` | Generate tests | `!npm test` injects live coverage |
| `/review-pr` | Review branch vs main | `!git diff main --stat` injects changes |
| `/explain` | Explain code | Routes to plan agent as subtask |
| `/commit` | Conventional commit | `!git diff --cached` injects staged diff |

---

### Skills (`skills/*/SKILL.md`)

On-demand knowledge packages. Unlike `AGENTS.md` (always active), skills only load when
the agent needs them — saving context window space. Each skill has a `name` + `description`
in frontmatter for discovery, and can bundle `references/`, `scripts/`, `examples/` assets.

**`git-conventions/`** — Branch naming, conventional commits, PR workflow, release process.
Includes a commit format reference doc and a branch name validation script.

**`opencode-*/`** — Nine comprehensive reference skills for the `@opencode-expert` agent.
Each contains the complete specification for one OpenCode feature type.

---

### Plugins (`plugins/*.ts`)

Lifecycle hooks in TypeScript/JavaScript. Auto-loaded at startup. Can intercept tool
calls, react to events, modify behavior, and define custom tools.

| Plugin | Hook | What It Does |
|--------|------|-------------|
| `security-guard.ts` | `tool.execute.before` | Blocks `rm -rf /`, SQL drops, fork bombs |
| `session-logger.ts` | `event` + `tool.execute.after` | Tracks session lifecycle and stats |
| `auto-format.js` | `tool.execute.after` | Runs prettier/black/gofmt after edits |

30+ hookable events available. Requires `@opencode-ai/plugin` in `package.json`.

---

### Custom Tools (`tools/*.ts`)

Functions that agents call during conversations, extending the 16 built-in tools.
Filename = tool name. Multiple named exports = namespaced tools (`file_export`).

| File | Tool Name(s) | What It Does |
|------|-------------|-------------|
| `project-info.ts` | `project-info` | Reads package.json metadata |
| `math.ts` | `math_add`, `math_multiply` | Two tools from one file |

---

### Modes (`modes/*.md`)

Tab-switchable behavior profiles. Same format as agents but for primary interaction.
Built-in: Build (makes changes) and Plan (read-only). Custom modes add more options.

| Mode | Purpose | Key Setting |
|------|---------|-------------|
| `refactor` | Improve code quality | Tests required before/after |
| `quick` | Fast simple tasks | Haiku model, 10 step limit |

---

### Themes (`themes/*.json`)

JSON color schemes for the TUI. Support hex colors, ANSI codes, dark/light variants,
and cross-references. The included `nord.json` demonstrates all 50+ color keys.

Activate with `/theme` command or `"theme": "nord"` in opencode.json.

---

### MCP Servers (`opencode.json` → `mcp`)

External service integrations via Model Context Protocol. Prefer the
[TTIntelligence MCP gateway](https://ttintelligence.tttech.com:8001/api/mcp-gateway)
over per-machine stdio setups — one endpoint, OAuth via Entra, every in-house server.
The shipped [`opencode.json`](opencode.json) has it wired in by default; see the
[root README](../README.md#mcp-setup--quick-reference) for setup notes.

---

### Formatters & Hooks (`opencode.json`)

Auto-format files after edits (formatter config) or trigger shell commands on events
(experimental hooks). Simpler alternatives to plugins for basic automation.

---

## The @opencode-expert Agent

The `@opencode-expert` agent is the centerpiece of this template. It can autonomously create
any OpenCode configuration primitive using its 9 bundled knowledge skills.

### How it works

1. You invoke `@opencode-expert` and describe what you want
2. The agent loads the relevant skill(s) to get the complete format specification
3. It creates the file(s) in the correct location with proper frontmatter/schema
4. It explains what was created and how to use it

### What it can create

| You say | It does |
|---------|---------|
| "Create a QA agent that only runs tests" | Creates `.opencode/agents/qa.md` with test-only permissions |
| "Add a /deploy command" | Creates `.opencode/commands/deploy.md` with variables |
| "Make a skill for our API standards" | Creates `.opencode/skills/api-standards/SKILL.md` with references dir |
| "Write a plugin that notifies on completion" | Creates `.opencode/plugins/notify.ts` with session.idle hook |
| "Add a tool that queries our database" | Creates `.opencode/tools/db-query.ts` with schema validation |
| "Configure the Sentry MCP server" | Edits `opencode.json` mcp section |
| "Create a dark theme matching our brand" | Creates `.opencode/themes/brand.json` |

### Knowledge skills (⭐ marked above)

Each `opencode-*` skill contains the **complete** specification for its feature type —
all YAML/JSON fields, all options, common patterns, and working examples. The agent
loads the relevant skill before creating anything, so it always has the full reference.

---

## Resources

- [OpenCode Docs](https://opencode.ai/docs/) — Official documentation
- [awesome-opencode](https://github.com/awesome-opencode/awesome-opencode) — Community plugins, themes, agents
- [Config Schema](https://opencode.ai/config.json) — JSON schema for opencode.json
- [Theme Schema](https://opencode.ai/theme.json) — JSON schema for themes
- [TTIntelligence Marketplace](https://ttintelligence.tttech.com/agent-marketplace) — discover & share agents/skills/prompts across teams
