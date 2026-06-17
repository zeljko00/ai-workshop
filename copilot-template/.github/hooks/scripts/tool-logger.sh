#!/bin/bash
# Tool logger — logs tool invocations for auditing
# Used by: .github/hooks/session-logger.json (preToolUse)

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
SESSION_ID=$(echo "$INPUT" | jq -r '.sessionId')
USER=${USER:-unknown}

echo "$TIMESTAMP,$USER,$SESSION_ID,tool_use,$TOOL_NAME" >> .copilot-audit.csv
