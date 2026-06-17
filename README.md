# ttcdev-awesome-copilot

Shared cross-team hub for AI coding tool configurations, MCP setups, and curated resources.

## TTIntelligence — the platform

All TTTech AI infrastructure lives at **[ttintelligence.tttech.com](https://ttintelligence.tttech.com/)**:

| | |
|---|---|
| **Agent marketplace** — shareable agents, skills, prompts; install with one slug | [`/agent-marketplace`](https://ttintelligence.tttech.com/agent-marketplace) |
| **MCP gateway** — single endpoint for every in-house MCP server (Fusion Safety, PTC, Parasoft, Atlassian, Bitbucket, …), OAuth via Entra | [`/api/mcp-gateway`](https://ttintelligence.tttech.com:8001/api/mcp-gateway) |
| **Chat / Documents / Indexes** | [`ttintelligence.tttech.com`](https://ttintelligence.tttech.com/) |

> Prefer the gateway over hand-rolled stdio MCP setups. One Bearer token, every server, no per-machine `uv run --directory /path/to/...` paths to maintain.

## Templates

| Template | What's inside | When to use |
|----------|--------------|-------------|
| [`copilot-template/`](copilot-template/) | `.github/` (agents, prompts, skills, hooks, instructions, workflows), `.vscode/mcp.json`, Copilot CLI MCP config — see [`copilot-template/.github/README.md`](copilot-template/.github/README.md) | You use GitHub Copilot (VS Code, Coding Agent, or CLI) |
| [`opencode-template/`](opencode-template/) | `opencode.json`, project-root `AGENTS.md`, plus `agents/`, `commands/`, `skills/`, `plugins/`, `tools/`, `modes/`, `themes/` — see [`opencode-template/README.md`](opencode-template/README.md) and the full **[CONFIG-REFERENCE.md](opencode-template/CONFIG-REFERENCE.md)** walkthrough | You use [OpenCode](https://opencode.ai) (open-source terminal agent) — connect GitHub Copilot as the only LLM provider |
| [`claude-template/`](claude-template/) | `CLAUDE.md`, `.mcp.json`, `.claude/` (agents, slash commands, skills, hooks, output styles, status line, keybindings, rules) plus an `example-plugin/` — see [`claude-template/README.md`](claude-template/README.md) | You use [Claude Code](https://docs.claude.com/en/docs/claude-code) (Anthropic's official CLI) |

All three templates wire the **MCP gateway** in as their default MCP server.

## GitHub Copilot CLI — terminal alternative to VS Code

If you have a Copilot subscription and prefer the terminal:

```bash
npm install -g @github/copilot         # install
copilot                                # launch — first run handles the GitHub OAuth
```

It uses **the same Copilot subscription** as VS Code Copilot Chat (and as our OpenCode setup) — no separate billing, no extra key. The MCP config drop-in lives at
[`copilot-template/copilot-cli.mcp-config.json`](copilot-template/copilot-cli.mcp-config.json) — copy it to `~/.copilot/mcp-config.json` and you get the TTIntelligence gateway in the CLI too.

Docs:
- [Install and authenticate](https://docs.github.com/en/copilot/how-tos/copilot-cli)
- [Customize Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot)
- [Adding MCP servers](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-mcp-servers)
- [Slash commands & prompts](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/manage-prompts)

> Heads-up: requests made through Copilot CLI **and** through OpenCode-via-Copilot do **not** show up in the [Copilot usage metrics dashboard](https://docs.github.com/en/copilot/concepts/copilot-usage-metrics/copilot-metrics). That dashboard only counts first-party IDE clients (VS Code, JetBrains, Visual Studio, Xcode, Eclipse). For per-session token / cost tracking use `opencode stats` or community plugins (see [Copilot stats note](#github-copilot-usage-stats--where-they-show-up) below).

## Claude Code — Anthropic's official CLI

If you have a Claude subscription (Pro, Max, Team) or an Anthropic API key:

```bash
npm install -g @anthropic-ai/claude-code   # install
claude                                     # launch — first run handles OAuth
```

The drop-in config lives at [`claude-template/`](claude-template/) — copy `claude-template/.mcp.json` to your project root and the `claude-template/.claude/` directory into your repo to get the gateway, the example agents, slash commands, skills, hooks, output styles, and status line all at once.

Docs:
- [Claude Code overview](https://docs.claude.com/en/docs/claude-code)
- [Subagents](https://docs.claude.com/en/docs/claude-code/sub-agents) · [Slash commands](https://docs.claude.com/en/docs/claude-code/slash-commands) · [Skills](https://docs.claude.com/en/docs/claude-code/skills)
- [Hooks](https://docs.claude.com/en/docs/claude-code/hooks) · [Settings](https://docs.claude.com/en/docs/claude-code/settings) · [MCP](https://docs.claude.com/en/docs/claude-code/mcp)

## MCP setup — quick reference

Point your tool at the gateway and you're done.

**VS Code Copilot Chat** — copy [`copilot-template/.vscode/mcp.json`](copilot-template/.vscode/mcp.json) to `.vscode/mcp.json` in your repo.

**GitHub Copilot CLI** — copy [`copilot-template/copilot-cli.mcp-config.json`](copilot-template/copilot-cli.mcp-config.json) to `~/.copilot/mcp-config.json`.

**OpenCode** — copy [`opencode-template/opencode.json`](opencode-template/opencode.json) to your project root, or merge its `mcp` block into an existing `opencode.json`.

**Claude Code** — copy [`claude-template/.mcp.json`](claude-template/.mcp.json) to your project root.

First call triggers a browser-based Entra device-code flow; subsequent calls are silent. Per-app authorization (Fusion Safety, PTC, …) is managed on your TTIntelligence user profile — if a tool returns 403, request access in the [marketplace](https://ttintelligence.tttech.com/agent-marketplace).

### When to add a local stdio server

Only when you genuinely need to:

- iterate on an MCP server you're **developing** locally (run it via `uv run --directory ./your-mcp-server`)
- talk to something the gateway doesn't yet front
- run a desktop-only binary the gateway can't proxy (e.g. Parasoft `cpptestmcp.exe` from a local install)

Refs:
- [VS Code MCP servers](https://code.visualstudio.com/docs/copilot/customization/mcp-servers) — stdio / http transport
- [Copilot CLI MCP](https://docs.github.com/en/copilot/how-tos/copilot-cli/customize-copilot/add-mcp-servers)
- [OpenCode MCP](https://opencode.ai/docs/) — stdio / sse / streamable-http
- [Claude Code MCP](https://docs.claude.com/en/docs/claude-code/mcp) — stdio / sse / http
- [Model Context Protocol](https://modelcontextprotocol.io/) · [FastMCP](https://gofastmcp.com/getting-started/welcome) · [MCP Servers Registry](https://github.com/modelcontextprotocol/servers)

## Team Config Repos

| Team | Repo |
|------|------|
| AEROSPIMS | [ai_agents](https://git.tttech.com/projects/AEROSPIMS/repos/ai_agents/browse) |
| VISION4 | [sxc-ai](https://git.tttech.com/projects/VISION4/repos/sxc-ai/browse) |
| TTCGEN | [githubconfig](https://git.tttech.com/projects/TTCGEN/repos/githubconfig/browse) |
| V3CORE | [v3core-ai](https://git.tttech.com/projects/V3CORE/repos/v3core-ai/browse) |
| TTCDEV (ebenstein) | [ai-release-notes](https://git.tttech.com/users/ebenstein/repos/ai-release-notes/browse) |
| TTCDEV | [vision3-camera-scroll-handover / agents-skills](https://git.tttech.com/projects/TTCDEV/repos/vision3-camera-scroll-handover/browse/agents-skills) |
| MOTION | [hackathon](https://git.tttech.com/projects/MOTION/repos/hackathon/browse) |

## Public Repos

- [awesome-copilot](https://github.com/github/awesome-copilot) — Curated list of Copilot resources
- [awesome-opencode](https://github.com/awesome-opencode/awesome-opencode) — Curated list of OpenCode resources

## Docs & References

- [Claude Code Docs](https://docs.claude.com/en/docs/claude-code)
- [GitHub Copilot Customization Cheat Sheet](https://docs.github.com/en/copilot/reference/customization-cheat-sheet)
- [Custom Agents Configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [Agent Skills (VS Code)](https://code.visualstudio.com/docs/copilot/customization/agent-skills)
- [Custom Instructions (VS Code)](https://code.visualstudio.com/docs/copilot/customization/custom-instructions)
- [Prompt Files (VS Code)](https://code.visualstudio.com/docs/copilot/customization/prompt-files)
- [Hooks Configuration](https://docs.github.com/en/copilot/reference/hooks-configuration)
- [GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli)
- [OpenCode Docs](https://opencode.ai/docs/)

## Hackathon Templates

The standalone Bitbucket hackathon repos
([copilot](https://git.tttech.com/projects/TTCDEV/repos/ai-hackathon-copilot-template/browse),
[opencode](https://git.tttech.com/projects/TTCDEV/repos/ai-hackathon-opencode-template/browse),
[mcp](https://git.tttech.com/projects/TTCDEV/repos/ttcdev-mcp-template/browse)) are kept as
event-time snapshots. **For everything else, use the templates in this repo** —
they're the canonical source and get the platform gateway/marketplace updates first.

## GitHub Copilot usage stats — where they show up

The official Copilot usage dashboard ([docs](https://docs.github.com/en/copilot/concepts/copilot-usage-metrics/copilot-metrics)) is **IDE-telemetry only** — VS Code, JetBrains, Visual Studio, Xcode, Eclipse. Requests made via OpenCode (or any third-party client connecting through `github.com/login/device`) never get tagged with IDE telemetry, so they don't appear there. There's no setting to make them show up — by design.

What you can use instead:

| Tool | What it tracks | Setup |
|---|---|---|
| `opencode stats` | OpenCode-side tokens & cost per session/model/project | Built-in CLI command — `opencode stats --days 7` |
| [`opencode-bar`](https://github.com/opgginc/opencode-bar) | Live token counter in your menubar | `npm install -g opencode-bar` |
| [`opencode-helicone-session`](https://opencode.ai/docs/providers) | Per-session traces in Helicone dashboard | `npm i -g opencode-helicone-session` + `"plugin": ["opencode-helicone-session"]` in `opencode.json` |
| [`opencode-wakatime`](https://opencode.ai/docs/ecosystem) | Wakatime time-tracking | Plugin install |

For org-level Copilot **seat utilization** (logins, active days, language coverage) the official dashboard still works — that data is seat-level, not request-level, so third-party clients don't break it.

## Blog Posts & Guides

- [Agentic AI in Our CI/CD Pipelines](https://confluencecloud.prod.tttech.com/wiki/spaces/AIWORKGRP/blog/2026/03/04/895680770/Agentic+AI+in+Our+CI+CD+Pipelines)
- [Agentic Coding: A Practical Guide](https://confluencecloud.prod.tttech.com/wiki/spaces/AIWORKGRP/pages/870088862/Table+of+Content+Sources)

## Contributing

Know of a team config repo, MCP server, or AI coding setup that isn't listed here? Please open a **pull request** — we want a complete list of all configurations in one place so everyone can benefit.
