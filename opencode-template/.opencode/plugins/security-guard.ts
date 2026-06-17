// Blocks dangerous shell commands before execution.
// Demonstrates: tool.execute.before hook
import type { Plugin } from "@opencode-ai/plugin"

const BLOCKED = [
  /rm\s+-rf\s+[/~]/, /DROP\s+(TABLE|DATABASE)/i, /TRUNCATE\s+TABLE/i,
  /mkfs\./, /:(){ :|:& };:/, /chmod\s+-R\s+777\s+\//,
]

export const SecurityGuard: Plugin = async () => ({
  "tool.execute.before": async (input, output) => {
    if (input.tool !== "bash") return
    const cmd = output.args?.command || ""
    for (const p of BLOCKED) {
      if (p.test(cmd)) throw new Error(`🛑 BLOCKED: matches ${p}`)
    }
  },
})
