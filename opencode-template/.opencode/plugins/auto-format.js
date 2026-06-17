// Auto-format files after agent edits. Demonstrates: tool.execute.after + shell exec
export const AutoFormat = async ({ $ }) => ({
  "tool.execute.after": async (input, output) => {
    if (input.tool !== "edit" && input.tool !== "write") return
    const f = output.args?.filePath || output.args?.file_path
    if (!f) return
    const fmts = { ".ts": "npx prettier --write", ".js": "npx prettier --write",
      ".tsx": "npx prettier --write", ".jsx": "npx prettier --write",
      ".py": "black", ".go": "gofmt -w" }
    const ext = f.slice(f.lastIndexOf("."))
    const cmd = fmts[ext]
    if (cmd) try { await $`${cmd} ${f} 2>&1` } catch {}
  },
})
