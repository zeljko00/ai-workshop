// Single-export tool. Filename = tool name: "project-info"
import { tool } from "@opencode-ai/plugin"

export default tool({
  description: "Get project metadata from package.json: name, version, deps, scripts",
  args: {},
  async execute(args, context) {
    const fs = await import("fs"), path = await import("path")
    const p = path.join(context.worktree, "package.json")
    if (!fs.existsSync(p)) return "No package.json found."
    const pkg = JSON.parse(fs.readFileSync(p, "utf-8"))
    return `**${pkg.name || "unnamed"}** v${pkg.version || "0.0.0"}\n` +
      `${pkg.description || ""}\n` +
      `Deps: ${Object.keys(pkg.dependencies||{}).length} prod, ${Object.keys(pkg.devDependencies||{}).length} dev\n` +
      `Scripts: ${Object.keys(pkg.scripts||{}).join(", ")}`
  },
})
