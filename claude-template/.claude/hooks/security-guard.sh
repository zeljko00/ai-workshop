#!/usr/bin/env bash
# PreToolUse(Bash) — block destructive shell commands before execution.
#
# Reads JSON on stdin: { tool_name, tool_input: { command }, … }
# To BLOCK: print a JSON decision to stdout AND exit 2.
# To ALLOW: exit 0 (no output needed).
set -euo pipefail

INPUT="$(cat)"
CMD="$(printf '%s' "$INPUT" | jq -r '.tool_input.command // ""')"

BLOCKED=(
  'rm[[:space:]]+-rf[[:space:]]+(/|\$HOME|~)'
  'DROP[[:space:]]+(TABLE|DATABASE)'
  'TRUNCATE[[:space:]]+TABLE'
  'mkfs\.'
  ':\(\)\{[[:space:]]*:\|:&[[:space:]]*\};:'
  'chmod[[:space:]]+-R[[:space:]]+777[[:space:]]+/'
  'curl[[:space:]]+[^|]*\|[[:space:]]*(sh|bash)'
  '>[[:space:]]*/dev/sda'
)

for pattern in "${BLOCKED[@]}"; do
  if [[ "$CMD" =~ $pattern ]]; then
    jq -n --arg reason "Blocked by security-guard: matches /$pattern/" '{
      hookSpecificOutput: {
        hookEventName: "PreToolUse",
        permissionDecision: "deny",
        permissionDecisionReason: $reason
      }
    }'
    exit 2
  fi
done

exit 0
