#!/bin/bash
# Security guard — blocks dangerous commands before execution
# Used by: .github/hooks/security.json (preToolUse)

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

if [ "$TOOL_NAME" = "bash" ] || [ "$TOOL_NAME" = "shell" ]; then
    COMMAND=$(echo "$INPUT" | jq -r '.toolArgs' | jq -r '.command // empty')

    # Block destructive filesystem commands
    if echo "$COMMAND" | grep -qE 'rm\s+-rf\s+/|DROP\s+TABLE|DROP\s+DATABASE|truncate\s+'; then
        echo '{"permissionDecision":"deny","permissionDecisionReason":"Destructive command blocked by security hook"}' | jq -c .
        exit 0
    fi

    # Block potential secret exposure
    if echo "$COMMAND" | grep -qiE '(password|api_key|secret|token)' && echo "$COMMAND" | grep -qE '(echo|cat|print|curl)'; then
        echo '{"permissionDecision":"deny","permissionDecisionReason":"Potential secret exposure blocked"}' | jq -c .
        exit 0
    fi
fi

# Allow everything else
exit 0
