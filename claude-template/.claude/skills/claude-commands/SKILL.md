---
name: claude-commands
description: Complete reference for Claude Code slash commands — Markdown prompt templates invoked with `/name`. Load this skill before creating or editing `.claude/commands/*.md`.
---

# Creating Claude Code Slash Commands

A slash command is a parameterizable prompt template. The user types `/name arg1 arg2`
and Claude expands the file's body into the next prompt, substituting `$ARGUMENTS`,
running embedded shell snippets, and inlining referenced files.

## File Location

| Scope   | Path                                | Invocation                |
|---------|-------------------------------------|---------------------------|
| Project | `.claude/commands/<name>.md`        | `/name` (or `/proj:name`) |
| User    | `~/.claude/commands/<name>.md`      | `/name` (or `/user:name`) |
| Plugin  | `<plugin>/commands/<name>.md`       | `/plugin-name:name`       |

### Namespacing

Subdirectories add a namespace prefix to the slash:

```
.claude/commands/git/sync.md   → /git:sync
.claude/commands/db/migrate.md → /db:migrate
```

## YAML Frontmatter

All fields are optional, but `description` is strongly recommended.

```yaml
---
description: One-line summary shown in the /-picker
argument-hint: "<file>"                # Shown in autocomplete as the expected argument
allowed-tools: Read, Edit, Bash(git:*) # Restricts which tools this command may use
model: sonnet                          # Override default model for this command
disable-model-invocation: false        # If true, only the user can run it (no auto-delegation)
---
```

### `allowed-tools` syntax

Same grammar as `permissions.allow` in settings.json:

```
Read, Write, Edit, Grep, Glob, Bash, WebFetch, WebSearch, Agent,
Bash(git:*)             — only git commands
Bash(npm test:*)        — only `npm test ...`
WebFetch(domain:github.com)
mcp__context7__*
Agent(review)           — may invoke this specific subagent
```

## Dynamic content in the body

Three substitutions happen *before* the prompt is sent to Claude:

| Form              | Replaced with                                                 |
|-------------------|---------------------------------------------------------------|
| `$ARGUMENTS`      | Everything the user typed after `/name`                        |
| `$1`, `$2`, …     | Positional arguments (`$1` = first space-delimited token)     |
| `` !`cmd` ``      | The stdout of `cmd`, run in a shell *before* the prompt sends |
| `@path/to/file`   | Inlines the file contents (Markdown-fenced)                   |

### Example using all four

```markdown
---
description: Generate a Conventional Commit message from staged changes
argument-hint: "[ticket id]"
allowed-tools: Read, Bash(git:*)
---

Generate a Conventional Commit for the currently staged changes.

- Status:      !`git status --short`
- Staged stat: !`git diff --cached --stat`
- Staged diff: !`git diff --cached`

Style sample — match the last 5 commit messages:
!`git log -5 --pretty=format:"%s"`

Ticket: $ARGUMENTS

Output the message inside a single fenced code block, ready to paste.
```

## Common Patterns

### Run a shell snippet to inject status
```markdown
- Current branch: !`git branch --show-current`
- Failing tests:  !`npm test --silent 2>&1 | tail -5`
```

### Delegate to a subagent
```markdown
---
description: Review the current PR
allowed-tools: Agent(review)
---

Delegate this review to the @review subagent, focusing on: $ARGUMENTS
```

### Include a reference doc
```markdown
Follow the style in @docs/styleguide.md when writing the new tests.
```

### Force the user-only path
```yaml
disable-model-invocation: true
```
Useful for risky actions (e.g. `/deploy`) — Claude won't auto-call it; only the user can.

## How Commands Show Up

- `/` in the prompt opens the picker, listing every command from every scope.
- Plugin commands are prefixed: `/myplugin:deploy`.
- The user can type the command name with arguments; positional args bind to `$1`, `$2`, …

## Pitfalls

- `` !`cmd` `` runs **before** Claude sees the prompt — long-running or interactive
  commands will hang the turn. Keep them under a few seconds.
- `@file` is a literal include, not a tool call. It must point at a path Claude can
  read (relative paths resolve from cwd).
- `allowed-tools` is *additive* with the session's permission rules — restrictions
  here cannot loosen the user's denies.
- A command with no frontmatter at all is still valid; the body becomes the prompt.
