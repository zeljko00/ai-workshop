---
name: claude-agents
description: Complete reference for creating Claude Code subagents — custom AI specialists with their own context window, tool allow-list, and model. Load this skill before creating, editing, or troubleshooting an `.claude/agents/*.md` file.
---

# Creating Claude Code Subagents

A subagent is a separate AI persona that the main Claude can delegate to via the
`Agent` tool. Each subagent runs in its **own context window** with its **own system
prompt** and a **restricted tool set**, so you can give it stricter permissions and
a narrower job than the main session.

## File Location

| Scope   | Path                              | When to use                          |
|---------|-----------------------------------|--------------------------------------|
| Project | `.claude/agents/<name>.md`        | Shared with the team via git         |
| User    | `~/.claude/agents/<name>.md`      | Personal across all your projects    |
| Plugin  | `<plugin>/agents/<name>.md`       | Bundled in a distributable plugin    |

Filename → agent name. `review.md` becomes `@review` / `Agent(subagent_type=review)`.

## YAML Frontmatter Schema

```yaml
---
# REQUIRED
name: review                           # Short identifier (matches filename)
description: >-                        # One sentence — Claude reads THIS to decide
  Read-only code reviewer. Use proactively for PR reviews and code audits.
                                       # whether to delegate. Be specific.

# OPTIONAL
model: opus                            # Alias: opus | sonnet | haiku | inherit
                                       # OR full ID: claude-opus-4-7
tools: Read, Grep, Glob, Bash, WebFetch
                                       # Comma-separated allow-list. Omit = inherits
                                       # the main session's tools. Empty = none.
---
```

### Tool names

Built-in tools you can list in `tools:`:

```
Read, Edit, Write, MultiEdit, NotebookEdit, Bash, Glob, Grep, WebFetch,
WebSearch, Agent, TodoWrite, BashOutput, KillShell, SlashCommand
```

MCP tools use the form `mcp__<server>__<tool>` (or `mcp__<server>__*` for all of
that server's tools).

### Choosing `description`

Claude uses the description to decide whether to delegate. Strong descriptions:

- name the **trigger** ("when the user mentions auth", "after a failing test")
- say what the agent **doesn't** do (it stops hallucination)
- include the phrase **"use proactively"** if you want the main agent to auto-invoke

Weak:  `"Reviews code."`
Strong: `"Read-only code reviewer. Use proactively before merging — analyzes diffs without touching files."`

## System Prompt (body)

Everything after the closing `---` is the system prompt for the subagent. Markdown.

```markdown
---
name: debug
description: Debugging specialist. Use proactively on failing tests or errors.
model: sonnet
tools: Read, Grep, Glob, Bash
---

You are a debugging specialist. Systematically diagnose problems.

## Method
1. Reproduce — read the error verbatim, re-run the failing command.
2. Isolate — narrow to file → function → line.
3. Trace — follow data flow.
4. Diagnose — root cause, not symptom.
5. Propose — minimal fix + why it works.

## Rules
- Do NOT modify code (Edit/Write not granted).
- Verify hypotheses by reading actual code, not guessing.
```

## Common Patterns

### Read-only reviewer
```yaml
tools: Read, Grep, Glob, Bash, WebFetch
# Omit Edit / Write / MultiEdit → agent literally cannot modify files.
```

### Doc writer (Markdown only)
```yaml
tools: Read, Edit, Write, Grep, Glob
```
Plus enforce in the system prompt: *"You may only edit `**/*.md` and `**/*.mdx` files."*

### Faster / cheaper sub-task agent
```yaml
model: haiku
tools: Read, Grep, Glob
```

### Inherits parent model (the default)
```yaml
# Just omit `model:` — useful when you want effort level to flow through.
```

## How Claude Picks an Agent

The main session sees the list of agents and their `description`s. When the
user request matches a description (or you've written *"use proactively"*),
Claude calls the `Agent` tool with `subagent_type: <name>`. The subagent
runs to completion, returns a single message, and its context window is
discarded — the main session only sees the final result.

You can also invoke manually:

- `/agents` opens a picker
- `@review` (or `@review please look at src/auth/`) delegates inline

## Pitfalls

- The subagent doesn't see the user's conversation — pass enough context
  in the delegation prompt. The main agent should brief it like a colleague.
- `tools:` is an allow-list. Forgetting to list `Bash` means it can't even
  run `git diff` — be deliberate.
- Description vs. system prompt: the *description* attracts work; the
  *system prompt* shapes how the work is done. Both matter.
