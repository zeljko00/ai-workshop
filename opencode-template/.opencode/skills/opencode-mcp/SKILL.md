---
name: opencode-mcp
description: Complete reference for configuring MCP (Model Context Protocol) servers in OpenCode — local stdio servers, remote HTTP/SSE servers, OAuth authentication, environment variables, and per-agent tool filtering. Load when adding or configuring MCP integrations.
---

# Configuring MCP Servers

## Location

MCP servers are configured in `opencode.json` under the `"mcp"` key.

## Transport Types

### Remote Server (HTTP/SSE)

Simplest — just a URL:
```json
"mcp": {
  "ttcdev-mcp-gateway": {
    "type": "remote",
    "url": "https://ttintelligence.tttech.com:8001/api/mcp-gateway"
  }
}
```

### Remote with OAuth

For servers requiring authentication:
```json
"mcp": {
  "sentry": {
    "type": "remote",
    "url": "https://mcp.sentry.dev/mcp",
    "oauth": {}
  }
}
```

Run `opencode mcp auth` to complete the OAuth flow.

### Local Server (stdio subprocess)

Launches a process that communicates over stdin/stdout:
```json
"mcp": {
  "filesystem": {
    "type": "local",
    "command": ["npx", "-y", "@modelcontextprotocol/server-filesystem", "."],
    "environment": {
      "NODE_ENV": "development"
    },
    "timeout": 10000
  }
}
```

### Local with Environment Variables

Use `{env:VAR}` for variable substitution:
```json
"mcp": {
  "postgres": {
    "type": "local",
    "command": ["npx", "-y", "@modelcontextprotocol/server-postgres"],
    "environment": {
      "DATABASE_URL": "{env:DATABASE_URL}"
    }
  }
}
```

## Full Schema

```json
"mcp": {
  "server-name": {
    // REQUIRED
    "type": "local" | "remote",

    // For "remote" type:
    "url": "https://...",
    "oauth": {},                    // Optional — enables OAuth flow

    // For "local" type:
    "command": ["cmd", "arg1"],     // Command + arguments array
    "environment": {},              // Environment variables for subprocess
    "timeout": 10000,               // Connection timeout in ms

    // SHARED (both types)
    "disabled": false               // Disable without removing config
  }
}
```

## Per-Agent MCP Tool Filtering

Use wildcards in agent `tools` map to control MCP tool access:

```yaml
# In agent .md frontmatter
tools:
  mymcp_*: false        # Disable all tools from "mymcp" server
  postgres_query: true   # Enable specific tool from "postgres" server
```

Or in `opencode.json` global tools:
```json
"tools": {
  "sentry_*": true,
  "filesystem_*": false
}
```

## Permission Control for MCP Tools

```json
"permission": {
  "mymcp_*": "ask"      // Require approval for all MCP tools
}
```

## CLI Management

```bash
opencode mcp add          # Interactive wizard to add MCP server
opencode mcp list         # Show configured servers and status
opencode mcp auth         # Authenticate with OAuth-based servers
opencode mcp debug        # Debug server connection issues
opencode mcp remove <n>   # Remove a server
```

## Common MCP Servers

```json
// TTIntelligence gateway — every in-house MCP server in one endpoint
"ttcdev-mcp-gateway": { "type": "remote", "url": "https://ttintelligence.tttech.com:8001/api/mcp-gateway" }

// Error tracking
"sentry": { "type": "remote", "url": "https://mcp.sentry.dev/mcp", "oauth": {} }

// File system access
"filesystem": { "type": "local", "command": ["npx", "-y", "@modelcontextprotocol/server-filesystem", "."] }

// PostgreSQL
"postgres": { "type": "local", "command": ["npx", "-y", "@modelcontextprotocol/server-postgres"], "environment": { "DATABASE_URL": "{env:DATABASE_URL}" } }

// GitHub
"github": { "type": "local", "command": ["npx", "-y", "@modelcontextprotocol/server-github"], "environment": { "GITHUB_TOKEN": "{env:GITHUB_TOKEN}" } }

// Puppeteer (browser)
"puppeteer": { "type": "local", "command": ["npx", "-y", "@modelcontextprotocol/server-puppeteer"] }
```

## Disabling a Server Without Removing It

```json
"mcp": {
  "postgres": {
    "type": "local",
    "command": ["..."],
    "disabled": true
  }
}
```
