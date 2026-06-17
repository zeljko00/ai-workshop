#!/usr/bin/env bash
# Claude Code status line. Runs after every assistant turn.
#
# Stdin (JSON, single object):
#   {
#     "session_id": "...",
#     "transcript_path": "...",
#     "cwd": "...",
#     "model": { "id": "...", "display_name": "..." },
#     "workspace": { "current_dir": "...", "project_dir": "..." },
#     "version": "...",
#     "output_style": { "name": "..." },
#     "cost":  { "total_cost_usd": 0.0, "total_duration_ms": 0, "total_lines_added": 0, "total_lines_removed": 0 },
#     "exceeds_200k_tokens": false
#   }
#
# Anything written to stdout becomes the status line. ANSI colors supported.
set -uo pipefail

INPUT="$(cat)"

MODEL=$(printf '%s' "$INPUT" | jq -r '.model.display_name // .model.id // "?"')
CWD=$(printf '%s'   "$INPUT" | jq -r '.workspace.current_dir // .cwd // "."')
STYLE=$(printf '%s' "$INPUT" | jq -r '.output_style.name // "Default"')
COST=$(printf '%s'  "$INPUT" | jq -r '(.cost.total_cost_usd // 0) | (. * 100 | floor) / 100')
ADD=$(printf '%s'   "$INPUT" | jq -r '.cost.total_lines_added   // 0')
DEL=$(printf '%s'   "$INPUT" | jq -r '.cost.total_lines_removed // 0')
OVER=$(printf '%s'  "$INPUT" | jq -r '.exceeds_200k_tokens // false')

BRANCH=$(git -C "$CWD" branch --show-current 2>/dev/null || echo "")
DIRTY=$(git -C "$CWD" status --porcelain 2>/dev/null | wc -l | tr -d ' ')

# ANSI: 1=bold, 2=dim, 31=red, 32=green, 33=yellow, 34=blue, 35=magenta, 36=cyan
ESC=$'\033'
RESET="${ESC}[0m"; DIM="${ESC}[2m"; BOLD="${ESC}[1m"
CYAN="${ESC}[36m"; GREEN="${ESC}[32m"; YELLOW="${ESC}[33m"; RED="${ESC}[31m"; MAGENTA="${ESC}[35m"

CTX_BADGE=""
[[ "$OVER" == "true" ]] && CTX_BADGE=" ${RED}>200k${RESET}"

GIT_BADGE=""
if [[ -n "$BRANCH" ]]; then
  if [[ "$DIRTY" -gt 0 ]]; then
    GIT_BADGE=" ${YELLOW}${BRANCH}*${RESET}"
  else
    GIT_BADGE=" ${GREEN}${BRANCH}${RESET}"
  fi
fi

printf '%s%s%s%s %s│%s %s%s%s %s│%s %s$%s%s %s│%s %s+%s/%s−%s%s%s\n' \
  "${BOLD}${CYAN}" "${MODEL}" "${RESET}" "${CTX_BADGE}" \
  "${DIM}" "${RESET}" "${MAGENTA}" "${STYLE}" "${RESET}" \
  "${DIM}" "${RESET}" "${GREEN}" "${COST}" "${RESET}" \
  "${DIM}" "${RESET}" "${GREEN}" "${ADD}" "${RED}" "${DEL}" "${RESET}" "${GIT_BADGE}"
