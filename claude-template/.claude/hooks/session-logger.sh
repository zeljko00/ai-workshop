#!/usr/bin/env bash
# SessionStart — append a one-line audit record for each Claude Code session.
#
# Reads JSON on stdin: { session_id, source, cwd, transcript_path, … }
# `source` is one of: startup | resume | clear | compact.
set -uo pipefail

INPUT="$(cat)"
LOG_DIR="${CLAUDE_PROJECT_DIR:-$PWD}/.claude/logs"
mkdir -p "$LOG_DIR"

SESSION_ID="$(printf '%s' "$INPUT" | jq -r '.session_id // "unknown"')"
SOURCE="$(printf '%s' "$INPUT"     | jq -r '.source     // "startup"')"
CWD="$(printf '%s' "$INPUT"        | jq -r '.cwd        // env.PWD')"
USER_NAME="${USER:-$(whoami 2>/dev/null || echo unknown)}"
TS="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

printf '%s\t%s\t%s\t%s\t%s\n' "$TS" "$USER_NAME" "$SOURCE" "$SESSION_ID" "$CWD" \
  >> "$LOG_DIR/sessions.tsv"

exit 0
