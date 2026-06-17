---
name: opencode-config
description: Complete reference for opencode.json configuration — models, providers, permissions, formatters, compaction, TUI settings, experimental hooks, keybinds, watcher, and config precedence. Load when editing opencode.json or troubleshooting configuration.
---

# Configuring opencode.json

## Location

- Project: `opencode.json` at project root (highest precedence)
- Global: `~/.config/opencode/opencode.json`
- Custom: path in `OPENCODE_CONFIG` env var
- Remote: `.well-known/opencode` endpoint (lowest precedence)

Schema: `https://opencode.ai/config.json` (add as `"$schema"` for editor autocomplete)

## Config Precedence (later overrides earlier)

1. Remote org config → 2. Global config → 3. Custom config → 4. Project config

Configs are **merged**, not replaced. Non-conflicting keys from all levels are preserved.

## Complete Schema Reference

```jsonc
{
  "$schema": "https://opencode.ai/config.json",

  // ── MODEL ─────────────────────────────────────────────────────────
  "model": "anthropic/claude-sonnet-4-20250514",  // Primary model (provider/model-id)
  "small_model": "anthropic/claude-haiku-4-5",    // For titles, summaries, quick tasks
  "default_agent": "build",                       // Default primary agent on startup

  // ── INSTRUCTIONS ──────────────────────────────────────────────────
  // Paths, globs, URLs — all combined additively
  "instructions": [
    ".opencode/instructions.md",
    "CONTRIBUTING.md",
    "docs/**/*.md",
    "https://example.com/standards.md"
  ],

  // ── PERMISSIONS ───────────────────────────────────────────────────
  // "allow" = auto-approve, "ask" = prompt, "deny" = block
  "permission": {
    "edit": "ask",                    // File modifications
    "bash": {                         // Shell commands with glob patterns
      "*": "ask",
      "git *": "allow",
      "npm test*": "allow",
      "rm *": "deny"
    },
    "webfetch": "ask",
    "websearch": "ask",
    "external_directory": "ask",      // Access files outside project
    "mymcp_*": "ask"                  // MCP server tools
  },

  // ── TOOLS ─────────────────────────────────────────────────────────
  // Global enable/disable. Empty = all enabled.
  "tools": {
    // "bash": false,
    // "mymcp_*": false
  },

  // ── PROVIDERS ─────────────────────────────────────────────────────
  // API keys set via `opencode auth login`. These are extra options.
  "provider": {
    "anthropic": {
      "options": { "timeout": 600000 }
    },
    "openai": {
      "options": { "apiKey": "{env:OPENAI_API_KEY}" }
    },
    "amazon-bedrock": {
      "options": { "region": "us-east-1", "profile": "default" }
    },
    "azure": {
      "options": { "baseURL": "{env:AZURE_OPENAI_ENDPOINT}" }
    }
  },

  // ── MCP SERVERS ───────────────────────────────────────────────────
  // See opencode-mcp skill for full reference
  "mcp": {},

  // ── AGENTS (inline alternative to .md files) ─────────────────────
  "agent": {
    "my-agent": {
      "description": "Inline agent definition",
      "mode": "subagent",
      "model": "anthropic/claude-sonnet-4-20250514",
      "prompt": ".opencode/prompts/my-prompt.md",
      "tools": { "bash": false }
    }
  },

  // ── FORMATTERS ────────────────────────────────────────────────────
  // Auto-format files after agent edits. $FILE replaced with path.
  "formatter": {
    "prettier": {
      "command": ["npx", "prettier", "--write", "$FILE"],
      "extensions": [".js", ".ts", ".jsx", ".tsx", ".css", ".json", ".md"]
    },
    "black": {
      "command": ["black", "$FILE"],
      "extensions": [".py"]
    },
    "gofmt": {
      "command": ["gofmt", "-w", "$FILE"],
      "extensions": [".go"]
    }
    // Set to false to disable all: "formatter": false
    // Disable specific: "prettier": { "disabled": true }
  },

  // ── PLUGINS (npm packages) ────────────────────────────────────────
  // Local plugins in .opencode/plugins/ auto-load. These are npm packages.
  "plugin": [
    // "opencode-wakatime",
    // "@my-org/custom-plugin"
  ],

  // ── THEME ─────────────────────────────────────────────────────────
  "theme": "opencode",               // Built-in or custom theme name

  // ── KEYBINDS ──────────────────────────────────────────────────────
  "keybinds": {
    // "switch_agent": "tab",
    // "submit": "enter"
  },

  // ── FILE WATCHER ──────────────────────────────────────────────────
  "watcher": {
    "ignore": ["node_modules/**", "dist/**", ".git/**", "*.log", "coverage/**"]
  },

  // ── COMPACTION ────────────────────────────────────────────────────
  "compaction": {
    "auto": true,                     // Auto-compact when context gets large
    "prune": true,                    // Remove old context after compaction
    "reserved": 10000                 // Token buffer to keep available
  },

  // ── TUI ───────────────────────────────────────────────────────────
  "tui": {
    "scroll_speed": 3,
    "scroll_acceleration": { "enabled": true },
    "diff_style": "auto"             // "auto" | "stacked"
  },

  // ── SHARING ───────────────────────────────────────────────────────
  "share": "manual",                  // "manual" | "auto" | "disabled"

  // ── AUTO-UPDATE ───────────────────────────────────────────────────
  "autoupdate": "notify",            // true | false | "notify"

  // ── EXPERIMENTAL ──────────────────────────────────────────────────
  "experimental": {
    // JSON-based hooks (simpler alternative to plugins)
    "hook": {
      "file_edited": {
        "*.ts": [{ "command": ["npx", "prettier", "--write"] }],
        "*.py": [{ "command": ["black"] }]
      },
      "session_completed": [
        { "command": ["notify-send", "OpenCode", "Done!"] }
      ]
    }
  }
}
```

## Variable Substitution

- `{env:VAR_NAME}` — inject environment variable value
- Works in: MCP commands, provider options, environment fields

## Common Minimal Configs

### Quick start (just model + instructions)
```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "anthropic/claude-sonnet-4-20250514",
  "instructions": [".opencode/instructions.md"]
}
```

### Locked-down (everything requires approval)
```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "anthropic/claude-sonnet-4-20250514",
  "permission": {
    "edit": "ask",
    "bash": { "*": "ask" },
    "webfetch": "ask"
  }
}
```

### Auto-approve common operations
```json
{
  "permission": {
    "edit": "allow",
    "bash": {
      "*": "allow",
      "rm *": "ask",
      "sudo *": "deny"
    }
  }
}
```
