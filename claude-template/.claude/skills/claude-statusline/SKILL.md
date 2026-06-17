---
name: claude-statusline
description: Complete reference for Claude Code status line scripts — the footer that runs after every assistant turn. Covers the stdin JSON payload, ANSI color usage, and common patterns.
---

# Status Line

The status line is a one- (or multi-) line footer that Claude Code renders
after every assistant turn. It runs a shell command, passes JSON on stdin, and
prints whatever the command writes to stdout.

## Configuration

In `settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "$CLAUDE_PROJECT_DIR/.claude/statusline.sh",
    "padding": 0
  }
}
```

| Field      | Meaning                                                        |
|------------|----------------------------------------------------------------|
| `type`     | Always `"command"` today                                        |
| `command`  | Absolute or `$CLAUDE_PROJECT_DIR`-relative path to a script    |
| `padding`  | Extra blank lines below the status line (0 = none)              |

Per-user scripts conventionally live at `~/.claude/statusline.sh`; project
scripts at `.claude/statusline.sh`. Either works as the `command`.

## Stdin payload

```json
{
  "session_id":       "ses_...",
  "transcript_path":  "/path/to/session.jsonl",
  "cwd":              "/abs/path",
  "model":            { "id": "claude-sonnet-4-6", "display_name": "Sonnet 4.6" },
  "workspace":        { "current_dir": "/abs/path", "project_dir": "/abs/path" },
  "version":          "2.x.x",
  "output_style":     { "name": "Default" },
  "cost": {
    "total_cost_usd":       0.42,
    "total_duration_ms":    12345,
    "total_lines_added":    87,
    "total_lines_removed":  12,
    "total_api_duration_ms": 8765
  },
  "exceeds_200k_tokens": false
}
```

Parse with `jq`:

```bash
INPUT="$(cat)"
MODEL=$(jq -r '.model.display_name' <<<"$INPUT")
COST=$(jq -r  '.cost.total_cost_usd' <<<"$INPUT")
```

## Output

- Anything written to **stdout** is rendered as the status line.
- ANSI color escapes are supported (`\033[…m`).
- Multi-line stdout becomes a multi-line status block.
- stderr is ignored.
- Non-zero exit codes don't break the session; the line just goes blank.

## ANSI cheat sheet

```
\033[0m   reset       \033[1m   bold       \033[2m   dim
\033[30m  black       \033[31m  red        \033[32m  green
\033[33m  yellow      \033[34m  blue       \033[35m  magenta
\033[36m  cyan        \033[37m  white
```

## Common patterns

### Branch + cost + style

```bash
MODEL=$(jq -r '.model.display_name' <<<"$IN")
COST=$(jq  -r '.cost.total_cost_usd' <<<"$IN")
BRANCH=$(git branch --show-current 2>/dev/null)
printf '\033[36m%s\033[0m │ \033[35m$%.2f\033[0m │ \033[32m%s\033[0m\n' \
  "$MODEL" "$COST" "$BRANCH"
```

### Warn when context is high

```bash
OVER=$(jq -r '.exceeds_200k_tokens' <<<"$IN")
[[ "$OVER" == "true" ]] && printf '\033[31m>200k tokens\033[0m '
```

### Show added/removed line counts

```bash
ADD=$(jq -r '.cost.total_lines_added'   <<<"$IN")
DEL=$(jq -r '.cost.total_lines_removed' <<<"$IN")
printf '\033[32m+%s\033[0m/\033[31m−%s\033[0m' "$ADD" "$DEL"
```

## Pitfalls

- The script runs **synchronously after every turn** — keep it under ~100 ms
  or the UX gets sluggish.
- Don't `cd` inside the script — Claude already passes you `cwd` and `workspace`.
- If you write to stderr or the script exits non-zero, the line silently blanks;
  test interactively with `echo "$JSON" | ./statusline.sh`.
- Avoid `tput`, which queries the terminal and slows things down. Use literal
  ANSI escapes.
- WSL: `git` commands work fine, but `notify-send` etc. won't — guard with
  `command -v` checks if you reuse the script across platforms.
