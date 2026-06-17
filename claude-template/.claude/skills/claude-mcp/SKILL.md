---
name: claude-mcp
description: Complete reference for configuring MCP (Model Context Protocol) servers in Claude Code — transports, scopes, environment expansion, OAuth. Load before adding or troubleshooting any MCP server.
---

# Configuring MCP Servers

MCP (Model Context Protocol) lets Claude talk to external tools and data sources —
filesystem servers, GitHub, Postgres, internal APIs. A server exposes "tools" that
Claude can call just like its built-ins.

## Where MCP servers are configured

| File                          | Scope    | Shared via git? | Notes                              |
|-------------------------------|----------|-----------------|------------------------------------|
| `<repo>/.mcp.json`            | project  | **yes**         | The usual place for team servers   |
| `~/.claude.json` → `mcpServers` | user   | no              | Your personal default set          |
| `~/.claude.json` → `projects[<path>].mcpServers` | local | no | Per-project but private to you   |

A name collision resolves: **local > project > user > plugin > claude.ai**.

## Top-level shape

```json
{
  "mcpServers": {
    "<server-name>": {
      "type": "stdio | sse | http",
      // …transport-specific fields…
      "env":     { "KEY": "value" },
      "timeout": 60000,
      "headers": { "Authorization": "Bearer ${TOKEN}" }
    }
  }
}
```

## Transports

### `stdio` — spawn a local process (default)

```json
"github": {
  "type": "stdio",
  "command": "npx",
  "args": ["-y", "@modelcontextprotocol/server-github"],
  "env": { "GITHUB_PERSONAL_ACCESS_TOKEN": "${GITHUB_TOKEN}" }
}
```

Use for:
- Node packages via `npx -y`
- Python packages via `uvx`
- Docker (`docker run -i --rm <image>`)
- Local binaries on `$PATH`

### `http` — modern remote (preferred for SaaS)

```json
"context7": {
  "type": "http",
  "url": "https://mcp.context7.com/mcp"
}
```

With auth:
```json
"internal": {
  "type": "http",
  "url": "https://mcp.internal.example.com/mcp",
  "headers": { "Authorization": "Bearer ${INTERNAL_TOKEN}" }
}
```

### `sse` — Server-Sent Events (legacy)

```json
"legacy": {
  "type": "sse",
  "url": "http://mcp.example.com:8080/sse",
  "headers": { "X-Tenant": "ttcontrol" }
}
```

Only use SSE for servers that haven't migrated to streamable HTTP yet.

### `http` with OAuth

```json
"linear": {
  "type": "http",
  "url": "https://mcp.linear.app/sse",
  "oauth": {
    "clientId": "lin_oauth_xxxxxxxx",
    "callbackPort": 8765,
    "scopes": "read write"
  }
}
```

Run `/mcp` in-session to trigger the OAuth flow (Claude opens a browser).

## Environment expansion

`.mcp.json` understands `$VAR` and `${VAR:-default}` syntax. Useful for
keeping secrets out of git:

```json
{
  "mcpServers": {
    "db": {
      "type": "stdio",
      "command": "python",
      "args": ["${CLAUDE_PROJECT_DIR}/mcp/db_server.py"],
      "env": {
        "DB_URL": "${DATABASE_URL:-postgresql://localhost/dev}",
        "API_KEY": "${OPS_API_KEY}"          // fails to load if unset
      }
    }
  }
}
```

`$CLAUDE_PROJECT_DIR` is exported automatically.

## CLI commands

```bash
claude mcp list                       # all servers, all scopes
claude mcp get <name>                 # full record for one server
claude mcp add <name> -- <cmd> [args] # add a stdio server
claude mcp add-json <name> '<json>'   # add any server type from JSON
claude mcp remove <name> --scope project
```

In-session: `/mcp` shows status, restarts servers, handles OAuth, and shows the
tool list.

## Enablement

A project-scoped `.mcp.json` is **trusted on first run** — Claude prompts the user.
Two settings.json keys control bulk behavior:

```json
{
  "enableAllProjectMcpServers": false,
  "enabledMcpjsonServers": ["context7", "github"]
}
```

Plus allow/deny lists:

```json
{
  "allowedMcpServers": [{ "serverName": "github" }],
  "deniedMcpServers":  [{ "serverName": "filesystem" }]
}
```

## Restricting MCP tools via permissions

Once a server is enabled, its tools show up as `mcp__<server>__<tool>`. Restrict in
`settings.json` → `permissions`:

```json
{
  "permissions": {
    "allow": ["mcp__context7__*"],
    "deny":  ["mcp__github__delete_repo"]
  }
}
```

## Pitfalls

- **First-run trust** — a freshly-cloned repo's `.mcp.json` requires the user to
  approve the servers. CI runs need `--dangerously-skip-permissions` or a
  preseeded trust list.
- **stdio servers re-spawn** each session; long warm-up scripts hurt UX.
- **`timeout`** is in milliseconds (unlike hooks, where it's seconds).
- **OAuth callback ports** must be free; pick something high and uncommon.
- **Header secrets** are interpolated *at load time* — change them in your shell
  env and restart Claude Code.
