#!/bin/bash
# Auto-format — runs prettier on edited files
# Used by: .github/hooks/auto-format.json (postToolUse)

INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

if [ "$TOOL_NAME" = "edit" ] || [ "$TOOL_NAME" = "create" ] || [ "$TOOL_NAME" = "str_replace_editor" ]; then
    FILE=$(echo "$INPUT" | jq -r '.toolArgs' | jq -r '.file // .path // empty')
    if [ -n "$FILE" ] && [ -f "$FILE" ]; then
        # Only format supported file types
        case "$FILE" in
            *.js|*.ts|*.jsx|*.tsx|*.json|*.css|*.scss|*.md|*.yaml|*.yml)
                npx prettier --write "$FILE" 2>&1 >&2
                ;;
        esac
    fi
fi

exit 0
