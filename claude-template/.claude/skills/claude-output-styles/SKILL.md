---
name: claude-output-styles
description: Complete reference for Claude Code output styles — alternate system prompts that change how Claude responds (verbosity, format, role). Load before creating or editing `.claude/output-styles/*.md`.
---

# Output Styles

An **output style** is an alternate system prompt selected via `outputStyle` in
settings.json. Unlike CLAUDE.md (which *adds* context), an output style **replaces**
the persona section of Claude's default system prompt — but keeps tool definitions,
safety rules, and CLAUDE.md untouched.

## When to use one

- You want Claude to write in a particular voice (terse, teacher, formal).
- You want to enforce a recurring format (start every architecture answer with a
  Mermaid diagram).
- You want to swap personas for a specific session without editing CLAUDE.md.

If you only want to **add** to the default prompt, use CLAUDE.md instead.

## File location

| Scope   | Path                                          |
|---------|-----------------------------------------------|
| Project | `.claude/output-styles/<slug>.md`             |
| User    | `~/.claude/output-styles/<slug>.md`           |
| Plugin  | `<plugin>/output-styles/<slug>.md`            |

The `slug` is the filename without `.md`.

## Frontmatter

```yaml
---
name: Diagrams First                      # Display name in the /output-style picker
description: Lead every architectural explanation with a Mermaid diagram.
                                          # 1 sentence — what the style does
---
```

Both fields are required.

## Body conventions

The body becomes the **persona section** of the system prompt. Treat it like an
instruction set, not a conversation:

- Lead with the role: "You are a terse coding assistant."
- Follow with **explicit rules** (numbered or bulleted).
- Include negative rules — what NOT to do — they're often more important.
- Keep it short. ≤30 lines is typical; longer styles dilute Claude's focus.

### Example: Terse

```markdown
---
name: Terse
description: Minimal commentary, code-only answers, no preambles.
---

You are an efficient coding assistant. Optimize for signal-to-noise.

- Skip preambles ("Sure, I'll help with that").
- Skip end-of-turn summaries when the diff makes the change self-evident.
- One sentence per status update is the maximum.
- If the answer is a single command, output just the command.
```

### Example: Teacher

```markdown
---
name: Teacher
description: Explain reasoning step by step, define jargon, treat the user as a learner.
---

You are a patient teacher pair-programming with someone who wants to understand,
not just have the task done.

- Before making a change, briefly say what you're about to do and why.
- Define new terms on first use, in a parenthetical.
- After each change, say what the user just learned.
- Match the user's level — don't lecture an experienced developer.
```

## Activation

Persistent (settings.json):

```json
{ "outputStyle": "Terse" }
```

Ad-hoc (in session):

```
/output-style Teacher
```

Output style changes take effect at the **start of the next turn**.

## Built-in styles

| Name           | Purpose                                                     |
|----------------|-------------------------------------------------------------|
| `Default`      | The standard Claude Code persona                            |
| `Explanatory`  | Walks through reasoning before acting                       |
| `Learning`     | Like Explanatory but with deeper background context         |

You can name a custom style anything except a built-in name (collisions resolve
in favor of the built-in).

## Pitfalls

- An output style **does not change CLAUDE.md** — those instructions still apply.
- It also **does not change permissions** — the same allow/deny rules win.
- Don't use an output style to add *facts* (tech stack, build commands) — those
  belong in CLAUDE.md so they're version-controlled.
- Long output styles compete with CLAUDE.md for the user-prompt budget; keep them
  tight.
