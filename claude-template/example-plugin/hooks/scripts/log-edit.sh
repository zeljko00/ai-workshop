#!/usr/bin/env bash
# Example plugin hook: log every file Claude edits to a per-project audit log.
# Demonstrates how to use $CLAUDE_PLUGIN_ROOT and $CLAUDE_PROJECT_DIR.
set -uo pipefail

INPUT="$(cat)"
FILE="$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // ""')"
TOOL="$(printf '%s' "$INPUT" | jq -r '.tool_name')"

LOG_DIR="${CLAUDE_PROJECT_DIR:-$PWD}/.claude/logs"
mkdir -p "$LOG_DIR"

printf '%s\t%s\t%s\n' "$(date -u +%FT%TZ)" "$TOOL" "$FILE" >> "$LOG_DIR/edits.tsv"
exit 0
