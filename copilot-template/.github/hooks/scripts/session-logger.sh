#!/bin/bash
# Session logger — logs session start events
# Used by: .github/hooks/session-logger.json (sessionStart)

INPUT=$(cat)
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
SESSION_ID=$(echo "$INPUT" | jq -r '.sessionId')
SOURCE=$(echo "$INPUT" | jq -r '.source // "unknown"')
USER=${USER:-unknown}

echo "$TIMESTAMP,$USER,$SESSION_ID,session_start,$SOURCE" >> .copilot-audit.csv
