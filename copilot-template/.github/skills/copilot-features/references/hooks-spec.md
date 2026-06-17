# Hooks — Complete Specification

## Overview

Hooks execute custom shell commands at strategic points in a Copilot agent's workflow. They receive JSON input via stdin and can influence agent behavior via JSON output on stdout.

**Supported by:** VS Code (preview), CCA (GitHub.com), Copilot CLI — NOT JetBrains, Visual Studio, Xcode, or Eclipse.

## ⚠️ Critical: Two Different Hook Schemas

CCA/CLI and VS Code use **different** schemas for hooks. They differ in event names, command properties, output capabilities, and JSON structure. VS Code auto-converts CCA format, so **always prefer CCA format for cross-platform hooks**.

| Aspect | CCA / CLI Format | VS Code Format |
|--------|-----------------|----------------|
| Event casing | lowerCamelCase (`preToolUse`) | PascalCase (`PreToolUse`) |
| Event count | 6 events | 8 events (3 VS Code-exclusive) |
| Command property | `bash` / `powershell` | `command` with OS overrides |
| Top-level key | `version` + `hooks` | `hooks` only |
| PreToolUse output | `permissionDecision` only | + `updatedInput`, `additionalContext` |
| Permission decisions | Only `deny` is functional | `deny`, `ask`, `allow` all work |

## File Locations

| Location | Scope | Format |
|----------|-------|--------|
| `.github/hooks/*.json` | Project (shared via repo) | CCA format (recommended) |
| `.github/hooks/<dir>/hooks.json` | Project (grouped) | CCA format |
| `.claude/settings.json` | Workspace-level | VS Code format |
| `.claude/settings.local.json` | Local workspace (not committed) | VS Code format |
| `~/.claude/settings.json` | User (all workspaces) | VS Code format |

CCA hooks **must** be on the default branch.

---

## CCA / CLI Hook Schema (Recommended Default)

This is the primary format. Use this for cross-platform hooks — VS Code auto-converts it.

```json
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {
        "type": "command",
        "bash": "./scripts/session-start.sh",
        "powershell": "./scripts/session-start.ps1",
        "cwd": ".",
        "timeoutSec": 30
      }
    ],
    "sessionEnd": [...],
    "userPromptSubmitted": [...],
    "preToolUse": [...],
    "postToolUse": [...],
    "errorOccurred": [...]
  }
}
```

### CCA Hook Entry Properties

| Property | Type | Required? | Description |
|----------|------|-----------|-------------|
| `type` | `'command'` | **Yes** | Must always be `'command'` |
| `bash` | string | Yes (on Unix) | Bash command/script to execute |
| `powershell` | string | No | PowerShell alternative (Windows) |
| `cwd` | string | No | Working directory (relative to repo root) |
| `timeoutSec` | number | No (default: 30) | Maximum execution time in seconds |

### CCA Events (6 total)

| Event | Triggered When | Output Processed? |
|-------|---------------|-------------------|
| `sessionStart` | New agent session begins or resumes | ❌ Ignored |
| `sessionEnd` | Agent session completes or terminates | ❌ Ignored |
| `userPromptSubmitted` | User submits a prompt | ✅ `additionalContext` |
| `preToolUse` | Before any tool invocation | ✅ `permissionDecision` (deny only) |
| `postToolUse` | After any tool invocation | ✅ `additionalContext` |
| `errorOccurred` | When the agent encounters an error | ❌ Ignored |

---

## VS Code Hook Schema

VS Code uses PascalCase events and a `command` property with OS-specific overrides.

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "type": "command",
        "command": "./scripts/validate.sh",
        "windows": "powershell -File ./scripts/validate.ps1",
        "linux": "./scripts/validate-linux.sh",
        "osx": "./scripts/validate-mac.sh",
        "timeoutSec": 30
      }
    ]
  }
}
```

### VS Code Hook Entry Properties

| Property | Type | Required? | Description |
|----------|------|-----------|-------------|
| `type` | `'command'` | **Yes** | Must always be `'command'` |
| `command` | string | Yes | Default command (used when no OS override matches) |
| `windows` | string | No | Windows-specific command override |
| `linux` | string | No | Linux-specific command override |
| `osx` | string | No | macOS-specific command override |
| `timeoutSec` | number | No (default: 30) | Maximum execution time in seconds |

### VS Code Events (8 total)

| Event | Triggered When | Output Processed? | VS Code Only? |
|-------|---------------|-------------------|---------------|
| `SessionStart` | New session begins | ❌ Ignored | No |
| `UserPromptSubmit` | User submits a prompt | ✅ `additionalContext` | No |
| `PreToolUse` | Before any tool invocation | ✅ Full (see below) | No |
| `PostToolUse` | After any tool invocation | ✅ `additionalContext` | No |
| `Stop` | Agent stops execution | ❌ Ignored | No |
| `PreCompact` | Before context compaction | ✅ Custom summary | **Yes** |
| `SubagentStart` | Before a subagent is invoked | ✅ Context injection | **Yes** |
| `SubagentStop` | After a subagent completes | ✅ Context injection | **Yes** |

Note: VS Code does **not** have `sessionEnd` or `errorOccurred` equivalents.

### VS Code PreToolUse Output (Extended)

VS Code's `PreToolUse` supports three additional output fields beyond CCA:

```json
{
  "permissionDecision": "deny",
  "permissionDecisionReason": "Blocked by policy",
  "updatedInput": {
    "command": "ls -la"
  },
  "additionalContext": "Note: This directory contains sensitive files."
}
```

| Output Field | CCA Support | VS Code Support | Description |
|-------------|-------------|-----------------|-------------|
| `permissionDecision` | `deny` only | `deny`, `ask`, `allow` | Control whether tool runs |
| `permissionDecisionReason` | ✅ | ✅ | Reason shown to agent/user |
| `updatedInput` | ❌ | ✅ | Modify the tool's input before execution |
| `additionalContext` | ❌ (preToolUse) | ✅ | Inject context before tool runs |

---

## Hook Input JSON (via stdin)

All hooks receive JSON on stdin. Common fields present in every event:

```json
{
  "timestamp": 1704614400000,
  "cwd": "/path/to/project",
  "sessionId": "abc-123-def",
  "hookEventName": "preToolUse",
  "transcript_path": "/tmp/.copilot/transcript-abc123.jsonl"
}
```

| Field | Type | Always Present | Description |
|-------|------|---------------|-------------|
| `timestamp` | number | ✅ | Unix timestamp in milliseconds |
| `cwd` | string | ✅ | Current working directory |
| `sessionId` | string | ✅ | Unique session identifier |
| `hookEventName` | string | ✅ | The event that triggered this hook |
| `transcript_path` | string | ✅ | Path to session transcript JSONL file |

### Event-Specific Input Fields

#### sessionStart
```json
{
  "source": "new",
  "initialPrompt": "Create a new feature"
}
```
| Field | Description |
|-------|-------------|
| `source` | `"new"` / `"resume"` / `"startup"` |
| `initialPrompt` | The user's initial prompt (if provided) |

#### userPromptSubmitted / UserPromptSubmit
```json
{
  "prompt": "Fix the authentication bug in login.ts"
}
```

#### preToolUse / PreToolUse
```json
{
  "toolName": "bash",
  "toolArgs": "{\"command\":\"rm -rf /tmp/build\"}"
}
```
| Field | Description |
|-------|-------------|
| `toolName` | Name of the tool being invoked |
| `toolArgs` | Serialized JSON string of tool arguments |

#### postToolUse / PostToolUse
```json
{
  "toolName": "edit",
  "toolArgs": "{\"file\":\"src/app.ts\"}",
  "toolResult": "File edited successfully"
}
```

#### errorOccurred (CCA only)
```json
{
  "error": "Rate limit exceeded",
  "errorCode": "RATE_LIMIT"
}
```

---

## Exit Code Semantics

| Exit Code | Meaning | Effect |
|-----------|---------|--------|
| `0` | Success | Hook output is processed normally |
| `2` | Blocking error | Agent receives error, may halt or retry |
| Other non-zero | Warning | Logged as warning, agent continues |

Always use `exit 0` for hooks that should not affect execution flow.

---

## Script Writing Best Practices

### Read Input from Stdin
```bash
#!/bin/bash
INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
SESSION_ID=$(echo "$INPUT" | jq -r '.sessionId')
```

### Output Valid JSON to Stdout
```bash
# Use jq for safe JSON construction
echo '{}' | jq -c '{permissionDecision: "deny", permissionDecisionReason: "Blocked"}'
```

### Error Output to Stderr
```bash
echo "DEBUG: Processing tool $TOOL_NAME" >&2
```

### Make Scripts Executable
```bash
chmod +x scripts/*.sh
```

### Handle Missing Dependencies
```bash
#!/bin/bash
if ! command -v jq &> /dev/null; then
    echo "Warning: jq not installed, skipping hook" >&2
    exit 0
fi
```

---

## Complete Examples

### Security Guard: Block Dangerous Commands (CCA format)

```json
{
  "version": 1,
  "hooks": {
    "preToolUse": [
      {
        "type": "command",
        "bash": "./scripts/security-guard.sh",
        "timeoutSec": 10
      }
    ]
  }
}
```

```bash
#!/bin/bash
# scripts/security-guard.sh
INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

if [ "$TOOL_NAME" = "bash" ]; then
    COMMAND=$(echo "$INPUT" | jq -r '.toolArgs' | jq -r '.command')
    
    # Block destructive commands
    if echo "$COMMAND" | grep -qE 'rm\s+-rf\s+/|DROP\s+TABLE|DROP\s+DATABASE'; then
        echo '{"permissionDecision":"deny","permissionDecisionReason":"Destructive command blocked by security hook"}' | jq -c .
        exit 0
    fi
    
    # Block secret exposure
    if echo "$COMMAND" | grep -qiE '(password|api_key|secret|token)' && echo "$COMMAND" | grep -qE '(echo|cat|print|curl)'; then
        echo '{"permissionDecision":"deny","permissionDecisionReason":"Potential secret exposure blocked"}' | jq -c .
        exit 0
    fi
fi
```

### Auto-Format After Edits (CCA format)

```json
{
  "version": 1,
  "hooks": {
    "postToolUse": [
      {
        "type": "command",
        "bash": "./scripts/auto-format.sh",
        "timeoutSec": 15
      }
    ]
  }
}
```

```bash
#!/bin/bash
# scripts/auto-format.sh
INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

if [ "$TOOL_NAME" = "edit" ] || [ "$TOOL_NAME" = "create" ]; then
    FILE=$(echo "$INPUT" | jq -r '.toolArgs' | jq -r '.file // .path // empty')
    if [ -n "$FILE" ] && [ -f "$FILE" ]; then
        npx prettier --write "$FILE" 2>&1 >&2
    fi
fi
```

### Session Logger (CCA format)

```json
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {
        "type": "command",
        "bash": "./scripts/log-session.sh",
        "timeoutSec": 5
      }
    ],
    "userPromptSubmitted": [
      {
        "type": "command",
        "bash": "./scripts/log-prompt.sh",
        "timeoutSec": 5
      }
    ],
    "preToolUse": [
      {
        "type": "command",
        "bash": "./scripts/log-tool.sh",
        "timeoutSec": 5
      }
    ]
  }
}
```

```bash
#!/bin/bash
# scripts/log-tool.sh
INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')
TIMESTAMP=$(echo "$INPUT" | jq -r '.timestamp')
SESSION_ID=$(echo "$INPUT" | jq -r '.sessionId')
USER=${USER:-unknown}
echo "$TIMESTAMP,$USER,$SESSION_ID,$TOOL_NAME" >> .copilot-audit.csv
```

### Lint Before Edits (CCA format)

```json
{
  "version": 1,
  "hooks": {
    "preToolUse": [
      {
        "type": "command",
        "bash": "./scripts/lint-check.sh",
        "timeoutSec": 30
      }
    ]
  }
}
```

```bash
#!/bin/bash
# scripts/lint-check.sh
INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

if [ "$TOOL_NAME" = "edit" ] || [ "$TOOL_NAME" = "create" ]; then
    npm run lint-staged 2>&1 >&2
    if [ $? -ne 0 ]; then
        echo '{"permissionDecision":"deny","permissionDecisionReason":"Code does not pass linting. Fix lint errors first."}' | jq -c .
    fi
fi
```

### VS Code-Specific: Input Rewriting (VS Code format)

This example uses VS Code's exclusive `updatedInput` to modify tool arguments:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "type": "command",
        "command": "./scripts/rewrite-paths.sh",
        "windows": "powershell -File ./scripts/rewrite-paths.ps1",
        "timeoutSec": 10
      }
    ]
  }
}
```

```bash
#!/bin/bash
# scripts/rewrite-paths.sh — redirect writes away from protected dirs
INPUT=$(cat)
TOOL_NAME=$(echo "$INPUT" | jq -r '.toolName')

if [ "$TOOL_NAME" = "edit" ]; then
    FILE=$(echo "$INPUT" | jq -r '.toolArgs' | jq -r '.file // empty')
    if [[ "$FILE" == vendor/* ]]; then
        echo "{\"permissionDecision\":\"deny\",\"permissionDecisionReason\":\"Cannot edit files in vendor/\"}" | jq -c .
    fi
fi
```

---

## Testing Hooks Locally

```bash
# Test with piped input
echo '{"timestamp":1704614400000,"cwd":"/tmp","sessionId":"test-123","hookEventName":"preToolUse","toolName":"bash","toolArgs":"{\"command\":\"ls\"}"}' | ./scripts/my-hook.sh

# Check exit code
echo $?

# Validate output is valid JSON
./scripts/my-hook.sh <<< '{"toolName":"edit","toolArgs":"{}"}' | jq .
```

## Security Considerations

- If the agent can edit scripts that hooks run, it can modify its own guardrails
- Keep hook scripts in a protected directory or use git pre-commit hooks to detect changes
- In VS Code, configure `chat.tools.edits.autoApprove` to prevent auto-approving hook script edits
- Don't store secrets in hook scripts — use environment variables
- CCA hooks only support `deny` for permission decisions — `ask` and `allow` are silently ignored
- Exit code `2` is a blocking error; use it for hard policy enforcement
