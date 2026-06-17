# example-plugin

A minimal Claude Code plugin that demonstrates the layout. After install you get:

| Asset | Path inside the plugin | Invocation |
|-------|-----------------------|-----------|
| Command | `commands/docstring.md` | `/example-plugin:docstring <file>` |
| Subagent | `agents/docstring-writer.md` | `@docstring-writer` |
| Skill | `skills/example-skill/SKILL.md` | Auto-loaded when relevant |
| Hook | `hooks/hooks.json` + `hooks/scripts/log-edit.sh` | Fires on Edit/Write/MultiEdit |

## Install locally (development)

```bash
/plugin install ./example-plugin
/reload-plugins                       # after edits
```

## Distribute via git

```bash
git tag v0.1.0
git push --tags
# Users: /plugin install <repo-url>#v0.1.0
```

## Distribute via marketplace

Add an entry to your marketplace repo's `.claude-plugin/marketplace.json`:

```json
{
  "plugins": [
    {
      "name":   "example-plugin",
      "source": "github",
      "repo":   "tttech/awesome-copilot",
      "path":   ".claude-template/example-plugin",
      "description": "Minimal Claude Code plugin layout demo"
    }
  ]
}
```

## What to change for your real plugin

1. Replace `plugin.json` metadata with your name, repo, license.
2. Replace `agents/`, `commands/`, `skills/`, `hooks/` with the assets you want to ship.
3. Use `${CLAUDE_PLUGIN_ROOT}` (not `${CLAUDE_PROJECT_DIR}`) for plugin-relative paths
   in hook scripts — the user's project is the cwd, not the plugin.
4. Drop a `.mcp.json` next to `plugin.json` if you want to ship MCP servers.
