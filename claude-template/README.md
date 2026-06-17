# .claude-template/ — Claude Code Configuration Template

A complete starter pack for [Claude Code](https://docs.claude.com/en/docs/claude-code),
Anthropic's official CLI. Every customization primitive is demonstrated with a working
example: agents, commands, skills, hooks, output styles, status line, MCP servers,
permissions, keybindings, rules, plugins.

**Self-bootstrapping:** the `@claude-expert` agent + 9 knowledge skills can scaffold
any new Claude Code feature for you without leaving the terminal.

---

## How to Use

### 1. Copy into your project

```bash
# Copy the .claude folder
cp -r .claude/ /path/to/your-project/.claude/

# Copy the MCP server config (lives at the REPO ROOT, not inside .claude/)
cp .mcp.json /path/to/your-project/

# Copy the project-context file (rename if you already have one)
cp CLAUDE.md /path/to/your-project/

# Optional: copy the example plugin to your own plugin repo
cp -r example-plugin/ /path/to/your-plugin-repo/
```

### 2. Customize for your project

```bash
cd /path/to/your-project

$EDITOR CLAUDE.md                 # tech stack, build commands, conventions
$EDITOR .claude/settings.json     # permissions, model, hooks
$EDITOR .mcp.json                 # which MCP servers your team uses

# Delete the examples you don't need
rm .claude/agents/security.md     # if you don't want a security audit agent
rm .claude/output-styles/teacher.md
# … keep what's useful, remove the rest
```

### 3. Start using it

```bash
claude                              # launch Claude Code
> @claude-expert add a /deploy command that runs make deploy
> @review look at the changes on this branch
> /commit                           # generate a Conventional Commit message
> /output-style Terse               # switch output style
```

### What goes where

| File / dir              | Location           | Required | Notes                                  |
|------------------------|---------------------|----------|----------------------------------------|
| `CLAUDE.md`            | **Project root**    | optional | Always-on project context              |
| `CLAUDE.local.md`      | **Project root**    | optional | Personal overrides (gitignored)        |
| `.mcp.json`            | **Project root**    | optional | MCP server config (team-shared)        |
| `.claude/`             | Project root        | required | Everything else                        |
| `~/.claude/`           | Home dir            | optional | Your personal defaults across projects |

### Cherry-picking individual features

Every feature is self-contained — copy only what you want:

```bash
# Just want the review agent?
cp .claude/agents/review.md /your-project/.claude/agents/

# Just want the security hook?
cp .claude/hooks/security-guard.sh /your-project/.claude/hooks/
# … then add the hook entry to .claude/settings.json

# Just want the expert agent for bootstrapping?
cp .claude/agents/claude-expert.md /your-project/.claude/agents/
cp -r .claude/skills/claude-*       /your-project/.claude/skills/
```

---

## What's Inside

```
.claude-template/
├── README.md                              ← You are here
├── CLAUDE.md                              # Generic project-context template
├── .mcp.json                              # MCP servers (HTTP, stdio, OAuth examples)
├── .gitignore                             # Ignores session logs + settings.local
│
├── .claude/
│   ├── settings.json                      # Permissions, env, hooks, statusLine, model
│   ├── settings.local.json.example        # Personal-override template
│   ├── statusline.sh                      # Status line script (model · cost · git)
│   ├── keybindings.json                   # Custom key bindings (lives in ~/.claude/)
│   │
│   ├── agents/                            # @-mention subagents
│   │   ├── review.md                      #   @review — read-only code reviewer
│   │   ├── docs.md                        #   @docs — Markdown-only writer
│   │   ├── debug.md                       #   @debug — investigation specialist
│   │   ├── security.md                    #   @security — vuln auditor
│   │   └── claude-expert.md               #   @claude-expert — scaffolds any feature
│   │
│   ├── commands/                          # /slash-command templates
│   │   ├── test.md                        #   /test — generate tests
│   │   ├── review-pr.md                   #   /review-pr — review branch vs main
│   │   ├── explain.md                     #   /explain — explain code for newcomers
│   │   └── commit.md                      #   /commit — Conventional Commit msg
│   │
│   ├── skills/                            # Bundled knowledge packages
│   │   ├── git-conventions/               #   Workflow skill (refs + scripts)
│   │   ├── claude-agents/                 #   ⭐ How to write agents
│   │   ├── claude-commands/               #   ⭐ How to write slash commands
│   │   ├── claude-skills/                 #   ⭐ How to write skills
│   │   ├── claude-hooks/                  #   ⭐ How to write hooks
│   │   ├── claude-mcp/                    #   ⭐ How to configure MCP
│   │   ├── claude-settings/               #   ⭐ How to edit settings.json
│   │   ├── claude-output-styles/          #   ⭐ How to write output styles
│   │   ├── claude-statusline/             #   ⭐ How to write a status line
│   │   └── claude-plugins/                #   ⭐ How to build plugins
│   │
│   ├── hooks/                             # Lifecycle scripts
│   │   ├── security-guard.sh              #   PreToolUse — block rm -rf, etc.
│   │   ├── auto-format.sh                 #   PostToolUse — prettier / ruff / gofmt
│   │   ├── session-logger.sh              #   SessionStart — audit log
│   │   └── notify-stop.sh                 #   Stop — desktop notification
│   │
│   ├── output-styles/                     # Alternate system prompts
│   │   ├── terse.md                       #   Minimal commentary
│   │   ├── diagrams-first.md              #   Mermaid before prose
│   │   └── teacher.md                     #   Explain reasoning, define jargon
│   │
│   └── rules/                             # Path-scoped instructions
│       └── python.md                      #   Loads only for **/*.py
│
└── example-plugin/                        # A minimal distributable plugin
    ├── .claude-plugin/plugin.json         #   Manifest
    ├── agents/docstring-writer.md
    ├── commands/docstring.md
    ├── skills/example-skill/SKILL.md
    ├── hooks/hooks.json + scripts/
    └── README.md
```

---

## Feature Overview

### CLAUDE.md — always-on project context

Loaded into every conversation. The file at `./CLAUDE.md` is for the team; you can
add a personal `./CLAUDE.local.md` (gitignored) and a global `~/.claude/CLAUDE.md`.
Discovery order: managed → user → project → local.

Run `/init` inside Claude Code to auto-generate a first draft.

### `.claude/rules/<name>.md` — path-scoped instructions

Like CLAUDE.md but only loaded when files matching `paths:` are touched. Keeps
your global context lean. Example: `python.md` activates only on `**/*.py`.

### Agents — `.claude/agents/<name>.md`

Subagents are specialists Claude can delegate to via the `Agent` tool. They run
in their own context window with a restricted tool allow-list, so you can give
them stricter permissions than the main session.

| Agent             | What it does                            | Tools                          |
|-------------------|------------------------------------------|--------------------------------|
| `@review`         | Read-only code reviewer                  | Read, Grep, Glob, Bash, WebFetch |
| `@docs`           | Markdown-only documentation writer       | Read, Edit, Write, Grep, Glob   |
| `@debug`          | Failing-test investigator                | Read, Grep, Glob, Bash          |
| `@security`       | Vulnerability auditor                    | Read, Grep, Glob, Bash, WebFetch |
| `@claude-expert`  | Scaffolds any Claude Code primitive      | Read, Edit, Write, Grep, Glob, Bash |

### Slash commands — `.claude/commands/<name>.md`

Reusable prompt templates invoked with `/name`. Support `$ARGUMENTS`, `` !`bash` ``
shell-injection, and `@file` literal includes.

| Command       | What it does                              | Dynamic content              |
|---------------|--------------------------------------------|------------------------------|
| `/test`       | Generate tests for a file/feature          | Live `npm test` output       |
| `/review-pr`  | Delegate PR review to @review              | `git diff main...HEAD` stat  |
| `/explain`    | Explain code for newcomers                 | —                            |
| `/commit`     | Conventional Commit from staged diff       | `git diff --cached` + style sample |

### Skills — `.claude/skills/<name>/SKILL.md`

On-demand knowledge packages. Only load when Claude judges them relevant, saving
context. Each skill is a directory that can also bundle `references/` and
`scripts/`.

- **`git-conventions`** — branch naming, Conventional Commits, PR & release workflow.
- **`claude-*` (×9)** — complete spec for every Claude Code primitive; used by
  the `@claude-expert` agent. Read them yourself to learn the format.

### Hooks — `.claude/settings.json` + `.claude/hooks/*.sh`

Shell scripts that fire on lifecycle events. Receive JSON on stdin; can block,
allow, or audit. Configured via the `hooks` block in settings.json.

| Hook                | Event             | What it does                                 |
|---------------------|-------------------|----------------------------------------------|
| `security-guard.sh` | `PreToolUse(Bash)` | Block `rm -rf /`, `DROP TABLE`, fork bombs   |
| `auto-format.sh`    | `PostToolUse(Edit\|Write\|MultiEdit)` | Run prettier / ruff / gofmt    |
| `session-logger.sh` | `SessionStart`     | Append a TSV audit record                    |
| `notify-stop.sh`    | `Stop`             | Desktop toast when Claude finishes a turn    |

### Output styles — `.claude/output-styles/<name>.md`

Alternate system prompts that change Claude's voice without changing what it knows.
Built-in styles: `Default`, `Explanatory`, `Learning`. Custom included:

- `Terse` — minimal commentary, code-only
- `Diagrams First` — Mermaid before prose
- `Teacher` — explain reasoning, define jargon

Activate with `/output-style <name>` or `"outputStyle"` in settings.json.

### Status line — `.claude/statusline.sh`

Runs after every assistant turn, receives JSON on stdin (model, cost, line counts,
git context), writes a colored footer to stdout. The included script shows model ·
output style · cost · `+/−` lines · branch.

### MCP servers — `.mcp.json` (project root)

External integrations via the Model Context Protocol. The included file demonstrates
**eight** transport patterns: stdio via `npx`, `uvx`, Docker, local module; HTTP;
HTTP with bearer auth; SSE legacy; HTTP with OAuth. Environment-variable expansion
(`${VAR:-default}`) is shown.

For the **TTCDev MCP gateway** (bitbucket, atlassian, ptc-mcp, fusion-safety-mcp,
parasoft-mcp, context7), use [`mcp/claude.mcp.json`](../mcp/claude.mcp.json) from this
repo — copy it to your project root as `.mcp.json`, fill in tokens, and you're done.

### Permissions — `.claude/settings.json` → `permissions`

Allow / ask / deny rules for tools. The included `settings.json` shows the full
grammar: `Bash(npm test:*)`, `Read(./src/**)`, `WebFetch(domain:github.com)`,
`mcp__context7__*`, `Agent(review)`. Default modes: `default`, `acceptEdits`,
`plan`, `bypassPermissions`. `additionalDirectories` extends scope beyond the
project root.

### Keybindings — `~/.claude/keybindings.json`

Customize every action: `chat:submit`, `chat:modelPicker`, `chat:thinkingToggle`,
chord shortcuts (`ctrl+x ctrl+e`). The included file rebinds the common ones.
**User-scoped only** — copy to `~/.claude/keybindings.json` to activate.

### Plugins — `example-plugin/`

A complete plugin layout shipping an agent, slash command, skill, and hook.
Install locally with `/plugin install ./example-plugin`, or distribute via git
tag or a marketplace.

---

## The `@claude-expert` Agent

The centerpiece of this template. It can autonomously create any Claude Code
primitive — agent, command, skill, hook, output style, status line, MCP server,
settings.json edit, plugin — by loading the matching knowledge skill first.

### How it works

1. You invoke `@claude-expert` and describe what you want.
2. The agent loads the matching `claude-*` skill (full format spec).
3. It creates the file(s) in the correct location with valid frontmatter.
4. It tells you the exact invocation (`/foo`, `@bar`, etc.).

### What it can create

| You say                                          | It does                                                    |
|--------------------------------------------------|------------------------------------------------------------|
| "Create a QA agent that only runs tests"         | Writes `.claude/agents/qa.md` with test-only tools         |
| "Add a /deploy command"                          | Writes `.claude/commands/deploy.md` with $ARGUMENTS        |
| "Make a skill for our API standards"             | Writes `.claude/skills/api-standards/SKILL.md`             |
| "Add a hook that lints staged files on Stop"     | Writes `.claude/hooks/lint-staged.sh` + settings.json entry |
| "Configure the Sentry MCP server"                | Edits `.mcp.json`                                          |
| "Create a verbose output style for design reviews" | Writes `.claude/output-styles/design-review.md`           |
| "Build a plugin that bundles all of the above"   | Creates a full plugin directory                            |

### Knowledge skills (⭐ marked above)

Each `claude-*` skill contains the **complete** specification for one primitive:
all frontmatter fields, allowed values, common patterns, working examples, and
pitfalls. The expert agent loads them on demand so it always has the full reference
without polluting the main context window.

---

## Resources

- [Claude Code Docs](https://docs.claude.com/en/docs/claude-code) — official documentation
- [Anthropic Cookbook](https://github.com/anthropics/anthropic-cookbook) — examples
- [Model Context Protocol](https://modelcontextprotocol.io/) — MCP spec
- [MCP Servers Registry](https://github.com/modelcontextprotocol/servers) — community servers
- [Settings JSON Schema](https://json.schemastore.org/claude-code-settings.json)
