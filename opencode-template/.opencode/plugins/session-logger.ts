// Logs session lifecycle events. Demonstrates: event hook + tool.execute.after
import type { Plugin } from "@opencode-ai/plugin"

const sessions = new Map<string, { start: number; tools: number; files: string[] }>()

export const SessionLogger: Plugin = async () => ({
  event: async ({ event }) => {
    const id = (event as any).properties?.id
    if (event.type === "session.created" && id)
      sessions.set(id, { start: Date.now(), tools: 0, files: [] })
    if (event.type === "session.idle" && id) {
      const s = sessions.get(id)
      if (s) console.log(`✅ ${Math.round((Date.now()-s.start)/1000)}s | ${s.tools} tools | ${s.files.length} files`)
    }
    if (event.type === "session.deleted" && id) sessions.delete(id)
  },
  "tool.execute.after": async (input) => {
    const s = sessions.get(input.sessionID)
    if (!s) return
    s.tools++
    if ((input.tool === "edit" || input.tool === "write") && input.args?.filePath)
      if (!s.files.includes(input.args.filePath)) s.files.push(input.args.filePath)
  },
})
