---
name: claude-plugins
description: Complete reference for building and distributing Claude Code plugins — bundles of agents, commands, skills, hooks, and MCP servers. Load before creating a plugin or a plugin marketplace entry.
---

# Plugins

A **plugin** is a single distributable directory that can ship:

- agents (`agents/*.md`)
- slash commands (`commands/*.md`)
- skills (`skills/<name>/SKILL.md`)
- hooks (`hooks/hooks.json`)
- MCP servers (`.mcp.json`)
- output styles (`output-styles/*.md`)
- a default `settings.json` block

Users install it once and get all of those at the same time.

## Minimal layout

```
my-plugin/
├── .claude-plugin/
│   └── plugin.json          # REQUIRED manifest
├── agents/
│   └── analyzer.md
├── commands/
│   └── analyze.md
├── skills/
│   └── analyze/
│       └── SKILL.md
├── hooks/
│   └── hooks.json
├── .mcp.json
└── README.md
```

## `plugin.json` manifest

```json
{
  "name": "my-plugin",
  "version": "1.0.0",
  "description": "What this plugin does",
  "author": { "name": "You", "email": "you@example.com" },
  "homepage": "https://github.com/you/my-plugin",
  "repository": { "type": "git", "url": "https://github.com/you/my-plugin.git" },
  "license": "MIT",
  "keywords": ["claude-code", "review", "security"]
}
```

`name` becomes the plugin's prefix in slash commands (`/my-plugin:analyze`) and
in the `/plugin` panel.

## Hooks inside a plugin

`hooks/hooks.json` has the same shape as the `hooks` block in settings.json:

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        { "type": "command", "command": "${CLAUDE_PLUGIN_ROOT}/scripts/guard.sh" }
      ]
    }
  ]
}
```

`$CLAUDE_PLUGIN_ROOT` resolves to the installed plugin directory at runtime.
Use it instead of `$CLAUDE_PROJECT_DIR` so the path is correct after install.

## Installing and using

```bash
/plugin install ./local-path                # local directory (dev)
/plugin install https://github.com/u/repo   # straight from git
/plugin install <name>                      # from a configured marketplace
/plugin list
/plugin disable <name>
/plugin remove  <name>
/reload-plugins                             # pick up edits during development
```

Once installed, plugin assets are namespaced:

- Slash command `analyze` becomes `/my-plugin:analyze`
- Agent `analyzer` is listed in `/agents` with the plugin prefix
- Skills, hooks, MCP servers, output styles auto-activate

## Marketplaces

A marketplace is a repo that hosts a list of plugins users can install by name.

```
marketplace-repo/
└── .claude-plugin/
    └── marketplace.json
```

```json
{
  "name": "ttcdev-plugins",
  "description": "TTCDev internal plugins",
  "plugins": [
    {
      "name":        "my-plugin",
      "source":      "github",
      "repo":        "ttcdev/my-plugin",
      "description": "What it does"
    }
  ]
}
```

Users register the marketplace once:

```bash
/plugin marketplace add ttcdev/marketplace-repo
/plugin install my-plugin
```

## Default settings shipped with a plugin

A plugin may ship `settings.json` at its root — these keys merge into the user's
effective settings when the plugin is enabled. Use sparingly; users typically
don't want plugins changing their permissions or model defaults silently.

## Pitfalls

- The `.claude-plugin/` directory is required; without `plugin.json` the install
  fails silently.
- A plugin's slash commands are prefixed automatically — calling `/analyze` won't
  hit a plugin command; the user must type `/my-plugin:analyze`.
- Paths inside hook commands, skill scripts, etc. must use `$CLAUDE_PLUGIN_ROOT`,
  not relative paths — the cwd is the user's project, not the plugin.
- Distribute via git tag for reproducibility; users can pin with
  `/plugin install <repo>#v1.2.3`.
- Don't bundle large binaries in the plugin repo — point at a release artifact
  and have a `scripts/install.sh` fetch it.
