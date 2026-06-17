---
name: claude-hooks
description: Complete reference for Claude Code hooks — shell commands that fire on lifecycle events (PreToolUse, PostToolUse, SessionStart, Stop, etc.). Load before adding or troubleshooting any hook in settings.json.
---

# Claude Code Hooks

A hook runs a shell command (or HTTP request) in response to a Claude Code event.
Hooks let you **block** dangerous tool calls, **audit** every action, or **automate**
follow-ups like formatting or notifications.

## Where hooks are configured

Hooks live in **settings.json** (any scope) under the `hooks` key:

```json
{
  "hooks": {
    "<EventName>": [
      {
        "matcher": "<regex or tool name>",
        "hooks": [
          {
            "type": "command",
            "command": "$CLAUDE_PROJECT_DIR/.claude/hooks/script.sh",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

Settings cascade: managed > local > project > user. Hooks from **all** scopes fire.

Plugins can also ship hooks via `<plugin>/hooks/hooks.json` with the same shape.

## Events

| Event              | When it fires                                                  | Can block? |
|--------------------|-----------------------------------------------------------------|------------|
| `SessionStart`     | New session, resume, clear, compact (see `matcher`)             | No         |
| `SessionEnd`       | Session is closing                                              | No         |
| `UserPromptSubmit` | User hits Enter on a prompt                                     | Yes        |
| `PreToolUse`       | Just before Claude calls a tool                                 | **Yes**    |
| `PostToolUse`      | Just after a tool call returns                                  | No         |
| `Notification`     | Claude needs attention (idle, awaiting approval)                | No         |
| `Stop`             | Claude finishes the turn and returns control                    | Yes (loop) |
| `SubagentStop`     | A subagent finishes                                             | Yes (loop) |
| `PreCompact`       | Auto-compaction is about to run                                 | No         |

### `matcher` semantics

- For `PreToolUse` / `PostToolUse`: a tool name (`Bash`), regex (`Bash|Edit`),
  or wildcard (`mcp__*`). Empty string matches all.
- For `SessionStart`: one of `startup`, `resume`, `clear`, `compact`,
  or pipe-separated (`startup|resume`).
- For other events: usually empty string (matches every fire).

## stdin payload

Every command hook receives a single JSON object on stdin. Common fields:

```json
{
  "session_id": "ses_…",
  "transcript_path": "/path/to/session.jsonl",
  "cwd": "/absolute/path",
  "hook_event_name": "PreToolUse",
  "tool_name": "Bash",
  "tool_input":  { "command": "rm -rf /" },
  "tool_response": { /* PostToolUse only */ },
  "source": "startup"        // SessionStart only
}
```

Read it with `jq`:

```bash
INPUT="$(cat)"
CMD=$(printf '%s' "$INPUT" | jq -r '.tool_input.command // ""')
```

## stdout / exit code protocol

| Exit | Meaning                                                          |
|------|------------------------------------------------------------------|
| `0`  | Success. Any stdout is appended to the transcript (informational). |
| `2`  | **Block** — only respected for blocking events (PreToolUse, UserPromptSubmit, Stop). stdout is shown to Claude as the rejection reason. |
| other| Non-blocking error. Logged to the user; the tool call proceeds.   |

For richer control, emit JSON to stdout:

```json
{
  "continue": true,
  "stopReason": "optional message shown to user if continue=false",
  "suppressOutput": false,
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "allow|ask|deny",
    "permissionDecisionReason": "shown to Claude"
  }
}
```

## Common patterns

### Block destructive Bash before it runs
```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        { "type": "command", "command": "$CLAUDE_PROJECT_DIR/.claude/hooks/security-guard.sh", "timeout": 5 }
      ]
    }
  ]
}
```
The script greps `tool_input.command` for `rm -rf /`, etc., and exits 2 with
a JSON decision payload when it matches.

### Auto-format after every edit
```json
{
  "PostToolUse": [
    {
      "matcher": "Edit|Write|MultiEdit",
      "hooks": [
        { "type": "command", "command": "$CLAUDE_PROJECT_DIR/.claude/hooks/auto-format.sh" }
      ]
    }
  ]
}
```

### Audit log on session start
```json
{
  "SessionStart": [
    {
      "matcher": "startup|resume",
      "hooks": [
        { "type": "command", "command": "$CLAUDE_PROJECT_DIR/.claude/hooks/session-logger.sh" }
      ]
    }
  ]
}
```

### Desktop notification when Claude finishes
```json
{
  "Stop": [
    { "matcher": "", "hooks": [{ "type": "command", "command": "$CLAUDE_PROJECT_DIR/.claude/hooks/notify-stop.sh" }] }
  ]
}
```

## Environment available to hook scripts

- `$CLAUDE_PROJECT_DIR` — absolute path of the project root
- All vars from `settings.json` → `env`
- Standard shell env (PATH, HOME, USER, …)

## Pitfalls

- **`timeout`** is in **seconds** (default 60). A slow hook stalls every tool call.
- A `PreToolUse` hook with exit code 2 **blocks** the tool — make sure that's
  what you want (returning a JSON decision is gentler than a hard block).
- Hooks fire **once per matching entry**, so two entries with the same matcher
  both fire. Combine them into one if you want a single script chain.
- WSL/Windows path differences: use `$CLAUDE_PROJECT_DIR` so scripts resolve
  the same way on every platform.
- Shell-only — no Node/Python interpreter is guaranteed. If you need richer
  logic, shell out to your own runtime with an explicit `#!/usr/bin/env python3`.
