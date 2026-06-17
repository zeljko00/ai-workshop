#!/usr/bin/env bash
# PostToolUse(Edit|Write|MultiEdit) — format the file Claude just changed.
#
# Reads JSON on stdin: { tool_name, tool_input: { file_path | … }, … }
# Best-effort: never block the agent; swallow formatter errors.
set -uo pipefail

INPUT="$(cat)"
FILE="$(printf '%s' "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // ""')"
[[ -z "$FILE" || ! -f "$FILE" ]] && exit 0

case "$FILE" in
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css|*.md)
    command -v npx >/dev/null && npx --no -- prettier --write "$FILE" >/dev/null 2>&1 || true
    ;;
  *.py)
    command -v ruff   >/dev/null && ruff format "$FILE"  >/dev/null 2>&1 || \
    command -v black  >/dev/null && black "$FILE"        >/dev/null 2>&1 || true
    ;;
  *.go)
    command -v gofmt  >/dev/null && gofmt -w "$FILE"     >/dev/null 2>&1 || true
    ;;
  *.rs)
    command -v rustfmt >/dev/null && rustfmt "$FILE"     >/dev/null 2>&1 || true
    ;;
esac

exit 0
