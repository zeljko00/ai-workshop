#!/usr/bin/env bash
# Stop — fired when Claude finishes a response and returns control to you.
#
# Reads JSON on stdin: { session_id, stop_hook_active, transcript_path, … }
# Useful for desktop notifications when a long task wraps up.
set -uo pipefail

INPUT="$(cat)"
TRANSCRIPT="$(printf '%s' "$INPUT" | jq -r '.transcript_path // ""')"
LAST_LINE="$(tail -n 1 "$TRANSCRIPT" 2>/dev/null | jq -r '.message.content[0].text // empty' 2>/dev/null | head -c 120)"
MSG="Claude finished${LAST_LINE:+: $LAST_LINE}"

if command -v notify-send >/dev/null 2>&1; then           # Linux
  notify-send -i terminal "Claude Code" "$MSG"
elif command -v osascript >/dev/null 2>&1; then           # macOS
  osascript -e "display notification \"${MSG//\"/\\\"}\" with title \"Claude Code\""
elif command -v powershell.exe >/dev/null 2>&1; then      # WSL → Windows toast
  powershell.exe -NoProfile -Command \
    "[reflection.assembly]::loadwithpartialname('System.Windows.Forms') | Out-Null; \
     [System.Windows.Forms.MessageBox]::Show('$MSG','Claude Code')" >/dev/null 2>&1 &
fi

exit 0
