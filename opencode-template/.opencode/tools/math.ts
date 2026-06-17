// Multi-export tool. Each named export → "math_add", "math_multiply"
import { tool } from "@opencode-ai/plugin"

export const add = tool({
  description: "Add two numbers",
  args: { a: tool.schema.number(), b: tool.schema.number() },
  async execute(args) { return `${args.a} + ${args.b} = ${args.a + args.b}` },
})

export const multiply = tool({
  description: "Multiply two numbers",
  args: { a: tool.schema.number(), b: tool.schema.number() },
  async execute(args) { return `${args.a} × ${args.b} = ${args.a * args.b}` },
})
