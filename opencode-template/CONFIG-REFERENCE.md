# opencode.json — Full Configuration Walkthrough

Everything you can put in `opencode.json`, with the **GitHub Copilot as your only LLM provider** path called out at every step. Hand this to a colleague who has a Copilot subscription and wants OpenCode running in 10 minutes.

> JSON Schema:  `"$schema": "https://opencode.ai/config.json"` — keep this at the top so VS Code / your editor gives you autocomplete and validation while you edit.

Files OpenCode reads, in priority order:

1. `./opencode.json` in the project root
2. `./opencode.jsonc` (same, but with `// comments`)
3. `~/.config/opencode/opencode.json` — your **global** config (applies to every project)
4. Bound env vars (`OPENCODE_*`)
5. The bundled `AGENTS.md` (project root) is *not* part of `opencode.json` — it's read separately, automatically.

Project config merges *on top of* global. So put your Copilot provider setup once in `~/.config/opencode/opencode.json` and you don't have to repeat it per repo.

---

## 0. The 30-second "Copilot only" setup

For a colleague who just wants it to work:

```bash
# 1. Install OpenCode (Mac/Linux/WSL):
curl -fsSL https://opencode.ai/install | bash

# 2. Launch it once:
opencode

# 3. Inside OpenCode, log in with Copilot:
/connect
# → pick "GitHub Copilot"
# → browser opens github.com/login/device → paste the 8-char code

# 4. Pick a model that your Copilot tier covers:
/models
# → e.g. github-copilot/claude-sonnet-4 or github-copilot/gpt-5
```

That's it. OpenCode stores the credential in `~/.local/share/opencode/auth.json`, so no API key lives in any config file.

To make Copilot the default model so `/models` doesn't have to be picked every session, drop this into `~/.config/opencode/opencode.json`:

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "model": "github-copilot/claude-sonnet-4",
  "small_model": "github-copilot/gpt-4o-mini"
}
```

The rest of this document explains every other knob you can turn.

---

## 1. Top-level keys at a glance

| Key | Type | Purpose |
|---|---|---|
| [`$schema`](#schema) | string | JSON Schema URL — enables editor autocomplete. |
| [`model`](#model--small_model) | `"provider/model"` | The primary LLM. |
| [`small_model`](#model--small_model) | `"provider/model"` | Cheap model for title generation, etc. |
| [`provider`](#provider) | object | Provider-specific options & custom providers. |
| [`permission`](#permission) | object | What the agent is allowed to do (edit / bash / webfetch / lsp / skill). |
| [`mcp`](#mcp) | object | External tools via Model Context Protocol. |
| [`agent`](#agent) | object | Override built-in agents (build, plan) and define subagents. |
| [`command`](#command) | object | Custom slash commands. |
| [`mode`](#mode) | object | Legacy alias for `agent` (still works). |
| [`instructions`](#instructions) | string[] | Extra context files/URLs loaded on top of `AGENTS.md`. |
| [`formatter`](#formatter) | object | Auto-format files after edits — disable built-ins or add custom. |
| [`lsp`](#lsp) | object | Add custom language servers. |
| [`theme`](#theme) | string | TUI theme name. |
| [`share`](#share) | `"manual"` / `"auto"` / `"disabled"` | Whether to publish session links. |
| [`autoupdate`](#autoupdate) | bool / `"notify"` | Auto-download new OpenCode releases. |
| [`snapshot`](#snapshot) | bool | File-change snapshots for undo. Default true. |
| [`experimental`](#experimental) | object | Unstable features. Hooks etc. live here. |
| [`username`](#username) | string | Override `$USER` in displayed messages. |

Two related files you might also want:

| File | Schema | Purpose |
|---|---|---|
| `~/.config/opencode/tui.json` | `https://opencode.ai/tui.json` | Keybindings (see [Keybinds](#keybinds)). |
| `~/.config/opencode/themes/<name>.json` | `https://opencode.ai/theme.json` | Custom themes. |

---

## 2. Detail

### `$schema`

```jsonc
{ "$schema": "https://opencode.ai/config.json" }
```

Tells your editor where to fetch the JSON Schema. Without it you lose autocomplete and inline error squiggles. Always include it.

---

### `model` & `small_model`

```jsonc
{
  "model":       "github-copilot/claude-sonnet-4",
  "small_model": "github-copilot/gpt-4o-mini"
}
```

- `model` — the LLM used for everything by default.
- `small_model` — used for cheap background work (session titles, summarisation, autocomplete reasoning). Pick the cheapest model your provider exposes.

Format is always `provider-id/model-id`. After running `/connect` for GitHub Copilot, run `/models` to see the exact IDs your subscription unlocks (Sonnet, GPT-4o, GPT-5, etc.).

> **Copilot tip:** model availability depends on subscription tier. Business and Pro+ have the widest set; Individual is more limited. If `/models` shows only a few entries, the rest are gated behind your plan, not OpenCode.

---

### `provider`

This is where you tune providers and/or define custom ones.

#### Configure an existing provider (e.g. GitHub Copilot)

You usually don't need to put anything here for Copilot — `/connect` handles the credential. But you can add per-provider options:

```jsonc
{
  "provider": {
    "github-copilot": {
      "options": {
        "timeout": 600000        // 10 min — useful for long Sonnet/GPT-5 turns
      }
    }
  }
}
```

#### Per-model options

Useful for reasoning effort / thinking budgets:

```jsonc
{
  "provider": {
    "github-copilot": {
      "models": {
        "claude-sonnet-4-5": {
          "options": {
            "thinking": { "type": "enabled", "budgetTokens": 16000 }
          }
        },
        "gpt-5": {
          "options": {
            "reasoningEffort": "high",
            "textVerbosity": "low"
          }
        }
      }
    }
  }
}
```

#### Add a custom provider (advanced, OpenAI-compatible endpoints)

```jsonc
{
  "provider": {
    "ttintelligence-llm": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "TTIntelligence Internal LLM",
      "options": {
        "baseURL": "https://ttintelligence.tttech.com/v1",
        "apiKey":  "{env:TTI_API_KEY}",
        "headers": { "X-Tenant": "ttcontrol" }
      },
      "models": {
        "internal-claude": {
          "name":  "Internal Claude (cached)",
          "limit": { "context": 200000, "output": 65536 }
        }
      }
    }
  }
}
```

`{env:NAME}` resolves at load time — keep keys out of the file.

> **Why you usually skip this:** Most TTTech colleagues should use GitHub Copilot (already paid for, no key juggling) or hit the TTIntelligence platform directly via [https://ttintelligence.tttech.com](https://ttintelligence.tttech.com). Custom providers are only for niche cases.

---

### `permission`

The single most useful knob. Controls what OpenCode will do without asking.

Three values: `"allow"`, `"ask"`, `"deny"`.

#### Coarse form (whole tool on/off)

```jsonc
{
  "permission": {
    "edit":     "ask",
    "bash":     "ask",
    "webfetch": "allow",
    "lsp":      "allow"
  }
}
```

#### Glob form (recommended)

```jsonc
{
  "permission": {
    "edit": {
      "*":                "ask",
      "**/secrets/**":    "deny",
      "**/*.md":          "allow"
    },
    "bash": {
      "*":                "ask",
      "git status":       "allow",
      "git log *":        "allow",
      "git diff *":       "allow",
      "git add *":        "allow",
      "git commit *":     "allow",
      "git push *":       "ask",
      "ls *":             "allow",
      "cat *":            "allow",
      "find *":           "allow",
      "grep *":           "allow",
      "npm test*":        "allow",
      "npm run lint*":    "allow",
      "npm run build*":   "ask",
      "pytest *":         "allow",
      "rm -rf *":         "deny",
      "sudo *":           "deny"
    },
    "skill": {
      "*":               "allow",
      "internal-*":      "deny",
      "experimental-*":  "ask"
    }
  }
}
```

Glob patterns match top-to-bottom; **first match wins**, so put the specific rules before the catch-all.

Supported permission keys:

| Key | What it gates |
|---|---|
| `edit` | Modifying files via the `edit` tool. |
| `bash` | Shell commands. |
| `webfetch` | The `webfetch` tool (HTTP GET to read web pages). |
| `lsp` | The LSP tool (jump to definition, find references). Experimental. |
| `skill` | Auto-loading skills from `.opencode/skills/`. |

---

### `mcp`

External tools and integrations. Two transport types:

#### Remote (HTTP / SSE)

```jsonc
{
  "mcp": {
    "ttcdev-mcp-gateway": {
      "type": "remote",
      "url":  "https://ttintelligence.tttech.com:8001/api/mcp-gateway",
      "enabled": true,
      "headers": { "X-Tenant": "ttcontrol" }   // optional
    }
  }
}
```

For remote MCPs that need OAuth (e.g. Sentry):

```jsonc
"sentry": {
  "type":  "remote",
  "url":   "https://mcp.sentry.dev/mcp",
  "oauth": {}
}
```

Run `opencode mcp auth` after adding it to complete the OAuth flow.

#### Local (stdio subprocess)

```jsonc
{
  "mcp": {
    "my-local-mcp": {
      "type": "local",
      "command": ["npx", "-y", "my-mcp-package"],
      "enabled": true,
      "environment": { "API_KEY": "{env:MY_KEY}" }
    }
  }
}
```

Set `"enabled": false` to keep a config block without loading it.

> **Recommendation at TTTech:** wire only the platform gateway — it fronts every in-house MCP server and several approved third-party ones, so you don't run servers locally.

---

### `agent`

Override the two built-in agents (`build` = makes changes; `plan` = read-only) and add your own subagents.

```jsonc
{
  "agent": {
    "build": {
      "mode": "primary",
      "model": "github-copilot/claude-sonnet-4",
      "permission": { "edit": "allow", "bash": "allow" }
    },
    "plan": {
      "mode": "primary",
      "model": "github-copilot/gpt-4o-mini",
      "permission": { "edit": "deny", "bash": "deny" }
    },
    "code-reviewer": {
      "description": "Reviews code for best practices and potential issues",
      "mode": "subagent",
      "model": "github-copilot/claude-sonnet-4",
      "prompt": "You are a code reviewer. Focus on security, performance, and maintainability.",
      "permission": { "edit": "deny" }
    }
  }
}
```

- `mode: "primary"` — switchable from the TUI with **Tab**.
- `mode: "subagent"` — invoked with `@name` from within a conversation.
- `prompt` can be inline text or `"{file:./prompts/my-prompt.md}"` to load from a file.

You can also define agents as standalone files in `.opencode/agents/*.md` with YAML frontmatter — same shape, just split out for readability.

---

### `command`

Custom slash commands.

```jsonc
{
  "command": {
    "test": {
      "template": "Run the full test suite with coverage report and show any failures.\nFocus on the failing tests and suggest fixes.",
      "description": "Run tests with coverage",
      "agent": "build",
      "model": "github-copilot/claude-sonnet-4"
    },
    "review": {
      "template": "Review the staged changes:\n!git diff --cached\n\nFocus on correctness, security, and clarity.",
      "description": "Review staged git changes",
      "agent": "code-reviewer"
    }
  }
}
```

The key (`test`, `review`) becomes the command. Templates support:

- `$ARGUMENTS` — text the user typed after `/test`.
- `!command` — runs `command` in a shell and inlines the stdout.
- `@filename` — inlines the contents of the named file.

You can also drop commands into `.opencode/commands/<name>.md` — same fields as frontmatter.

---

### `mode`

Legacy name for `agent`. The OpenCode docs use both. Treat them as the same key — newer projects should write `agent`.

---

### `instructions`

Extra context files / URLs loaded **on top of** the project-root `AGENTS.md`:

```jsonc
{
  "instructions": [
    "CONTRIBUTING.md",
    "docs/guidelines.md",
    ".cursor/rules/*.md",
    "https://raw.githubusercontent.com/ttcontrol/standards/main/AGENTS.md"
  ]
}
```

Globs and HTTPS URLs both work. Loaded in order, concatenated into the system prompt.

> If you already have an `AGENTS.md` at the project root you usually don't need this — it's for *additional* sources or shared org-wide rules.

---

### `formatter`

Run formatters automatically after each `edit`.

#### Disable a built-in

```jsonc
{ "formatter": { "prettier": { "disabled": true } } }
```

OpenCode ships built-ins for prettier, black, gofmt, rustfmt, etc. — they fire automatically on matching extensions.

#### Add a custom

```jsonc
{
  "formatter": {
    "ruff": {
      "command":     ["uv", "run", "ruff", "format", "$FILE"],
      "extensions":  [".py"],
      "environment": { "RUFF_NO_CACHE": "1" }
    }
  }
}
```

`$FILE` is substituted with the path to the edited file.

---

### `lsp`

Add language servers OpenCode doesn't know about.

```jsonc
{
  "lsp": {
    "custom-lsp": {
      "command":    ["custom-lsp-server", "--stdio"],
      "extensions": [".custom"]
    }
  }
}
```

Once the experimental `lsp` permission is `"allow"`, the agent can call go-to-definition, find-references, and hover queries through this LSP.

---

### `theme`

```jsonc
{ "theme": "nord" }
```

Set to any installed theme name. Drop custom themes at `~/.config/opencode/themes/<name>.json` with `$schema: https://opencode.ai/theme.json`. The template includes a working `themes/nord.json` example.

Activate at runtime with `/theme`.

---

### `share`

```jsonc
{ "share": "manual" }    // default — only when you run /share
{ "share": "auto" }      // upload every session
{ "share": "disabled" }  // never upload, hide the option entirely
```

**For TTTech use, set `"share": "disabled"`** in your global config — session contents are uploaded to opencode.ai's servers, which is fine for personal projects but not for corporate code.

---

### `autoupdate`

```jsonc
{ "autoupdate": false }       // never update automatically
{ "autoupdate": "notify" }    // tell me, but don't pull
{ "autoupdate": true }        // default — fetch on startup
```

---

### `snapshot`

```jsonc
{ "snapshot": false }
```

Snapshots let you `session.undo` / `session.redo` across edits. Default is `true`. Disable only if disk usage on huge repos becomes a problem; you lose undo if you do.

---

### `experimental`

Unstable; opt-in. Today this is where lifecycle **hooks** live:

```jsonc
{
  "experimental": {
    "hook": {
      "file_edited": {
        "*.py": [
          { "command": ["uv", "run", "ruff", "format", "$FILE"] }
        ]
      },
      "session_completed": [
        { "command": ["notify-send", "OpenCode done"] }
      ]
    }
  }
}
```

Schema changes occasionally — check `/docs/config` if a hook stops firing.

---

### `username`

```jsonc
{ "username": "lukas" }
```

Just cosmetic — overrides the OS username in `User:` labels.

---

### Keybinds

Lives in a separate file: `~/.config/opencode/tui.json`. Not in `opencode.json`.

```jsonc
{
  "$schema": "https://opencode.ai/tui.json",
  "keymap": {
    "leader": "ctrl+x",
    "leader_timeout": 2000,
    "sections": {
      "session": {
        "session.export":  "<leader>x,ctrl+shift+x",
        "session.copy":    ["<leader>y", "ctrl+shift+c"],
        "session.compact": "none"
      }
    }
  }
}
```

- `"none"` disables a default binding.
- Comma-separated string = multiple bindings.
- Array of strings = also multiple bindings (use when one contains a comma).
- The full list of sections is `global`, `session`, `prompt`, `autocomplete`, `input`. Run `opencode --help` or the docs page for the full default keymap.

---

## 3. Environment variables (`OPENCODE_*`)

A handful of things are configured outside JSON:

| Variable | Effect |
|---|---|
| `OPENCODE_CONFIG` | Path to a non-default config file. |
| `OPENCODE_SERVER_PASSWORD` | HTTP basic-auth password for `opencode serve`. |
| `OPENCODE_SERVER_USERNAME` | Same, username (default `opencode`). |
| `OPENCODE_LOG_LEVEL` | `debug` / `info` / `warn` / `error`. |
| Any `{env:NAME}` placeholder in `opencode.json` | Substituted at load time. |

You can also export provider-specific keys (e.g. `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`) and OpenCode will pick them up without a `/connect`. **You don't need any of these if you're using GitHub Copilot** — `/connect` writes a credential file and OpenCode reads it directly.

---

## 4. A complete, convenient `opencode.json` — Copilot-only

Drop this into either project root or `~/.config/opencode/opencode.json`. Adjust the model after `/models` shows you what's available on your subscription.

```jsonc
{
  "$schema": "https://opencode.ai/config.json",

  // ── Models ──────────────────────────────────────────────────────────
  "model":       "github-copilot/claude-sonnet-4",
  "small_model": "github-copilot/gpt-4o-mini",

  // ── Privacy: never auto-upload sessions ─────────────────────────────
  "share":      "disabled",
  "autoupdate": "notify",

  // ── Permissions: cautious by default, fast on safe stuff ────────────
  "permission": {
    "edit":     "ask",
    "webfetch": "allow",
    "bash": {
      "*":             "ask",
      "git status":    "allow",
      "git log *":     "allow",
      "git diff *":    "allow",
      "git add *":     "allow",
      "git commit *":  "allow",
      "git push *":    "ask",
      "ls *":          "allow",
      "cat *":         "allow",
      "find *":        "allow",
      "grep *":        "allow",
      "head *":        "allow",
      "tail *":        "allow",
      "npm test*":     "allow",
      "npm run lint*": "allow",
      "npm run build*":"ask",
      "pytest *":      "allow",
      "uv run *":      "allow",
      "rm -rf *":      "deny",
      "sudo *":        "deny"
    }
  },

  // ── MCP: the TTIntelligence gateway (every in-house server, one endpoint) ──
  "mcp": {
    "ttcdev-mcp-gateway": {
      "type": "remote",
      "url":  "https://ttintelligence.tttech.com:8001/api/mcp-gateway",
      "enabled": true
    }
  },

  // ── Agents: keep the defaults, add a read-only reviewer ─────────────
  "agent": {
    "code-reviewer": {
      "description": "Reviews staged or branch changes",
      "mode":  "subagent",
      "model": "github-copilot/claude-sonnet-4",
      "prompt": "You are a code reviewer. Focus on security, performance, and maintainability.",
      "permission": { "edit": "deny", "bash": "deny" }
    }
  },

  // ── Slash commands you'll actually use ──────────────────────────────
  "command": {
    "review": {
      "template": "Review the staged changes:\n!git diff --cached\n\nFocus on correctness, security, and clarity.",
      "description": "Review staged git changes",
      "agent": "code-reviewer"
    },
    "commit": {
      "template": "Write a conventional commit message for these staged changes:\n!git diff --cached\n\nMatch the project's existing style; use ! git log --oneline -10 as reference.",
      "description": "Conventional commit message"
    }
  },

  // ── Auto-format Python with ruff (matches our standard) ─────────────
  "formatter": {
    "ruff-format": {
      "command":    ["uv", "run", "ruff", "format", "$FILE"],
      "extensions": [".py"]
    }
  },

  // ── TUI niceties ────────────────────────────────────────────────────
  "theme": "nord"
}
```

---

## 5. First-run checklist for colleagues

1. **Install:** `curl -fsSL https://opencode.ai/install | bash`
2. **Drop in the config** above as `~/.config/opencode/opencode.json` (global) — they'll get the same defaults in every repo.
3. **Open a project, run:** `opencode`
4. **In-app:** `/connect` → GitHub Copilot → visit device URL → enter code.
5. **In-app:** `/models` → confirm `github-copilot/claude-sonnet-4` (or whichever you chose) appears. If not, pick another model from the list and update `model:` in the config.
6. **Drop an `AGENTS.md`** at the project root with tech stack + build/run/test commands (template at [`AGENTS.md`](AGENTS.md)).
7. **Optional:** copy the rest of this template (`agents/`, `commands/`, `skills/`, `plugins/`, `tools/`, `modes/`, `themes/`) into `.opencode/` of the project to get the example primitives. See [`README.md`](README.md).

Once they hit `/share` is denied, `/models` shows their Copilot models, and the TTIntelligence gateway responds — they're set.

---

## 6. Where to read next

- [OpenCode docs index](https://opencode.ai/docs/) — every page above maps to a doc here.
- [Providers](https://opencode.ai/docs/providers) — `/connect` flow, custom providers.
- [Models](https://opencode.ai/docs/models) — per-model options, reasoning.
- [Permissions](https://opencode.ai/docs/permissions) — glob form details.
- [MCP servers](https://opencode.ai/docs/mcp-servers) — transport types.
- [Agents](https://opencode.ai/docs/agents), [Commands](https://opencode.ai/docs/commands), [Skills](https://opencode.ai/docs/skills), [Plugins](https://opencode.ai/docs/plugins), [Tools](https://opencode.ai/docs/tools), [Modes](https://opencode.ai/docs/modes), [Themes](https://opencode.ai/docs/themes), [Keybinds](https://opencode.ai/docs/keybinds), [Share](https://opencode.ai/docs/share), [Rules / instructions](https://opencode.ai/docs/rules), [LSP](https://opencode.ai/docs/lsp), [Server mode](https://opencode.ai/docs/server).
