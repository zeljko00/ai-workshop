---
name: claude-skills
description: Complete reference for Claude Code skills — bundled knowledge packages with their own directory, scripts, and references. Load this skill before creating or editing `.claude/skills/<name>/SKILL.md`.
---

# Creating Claude Code Skills

A **skill** is a self-contained directory that bundles instructions plus any
supporting files (reference docs, scripts, example fixtures). Unlike CLAUDE.md
(always loaded) and rules (auto-loaded by path), skills load **on demand** when
Claude decides they're relevant — saving context window for everything else.

## File Layout

```
.claude/skills/<skill-name>/
├── SKILL.md          # Required. Frontmatter + body.
├── references/       # Optional. Deep-dive docs Claude reads when needed.
│   └── *.md
├── scripts/          # Optional. Executable helpers the skill invokes.
│   └── *.sh
└── examples/         # Optional. Fixture inputs/outputs to ground the agent.
    └── *
```

| Scope   | Path                                       |
|---------|--------------------------------------------|
| Project | `.claude/skills/<name>/SKILL.md`           |
| User    | `~/.claude/skills/<name>/SKILL.md`         |
| Plugin  | `<plugin>/skills/<name>/SKILL.md`          |

Directory name = skill name. Use kebab-case.

## SKILL.md Frontmatter

```yaml
---
# REQUIRED
name: git-conventions                     # Matches the directory name
description: >-                           # 1–2 sentences. Claude uses this to
  Team git workflow — branch naming,      # decide WHEN to load the skill.
  Conventional Commits, PR process.       # Be specific about triggers.

# OPTIONAL
allowed-tools: Read, Bash(git:*)          # Restricts tools while this skill is loaded
---
```

### Writing a strong description

Claude reads the description (not the body) to decide whether to pull a skill
into context. Include:

- the **domain** (git, postgres, our internal SDK)
- the **trigger** (when committing, when writing migrations)
- the **deliverable** (a commit message, a migration script)

Bad:  `"Helps with git."`
Good: `"Team git workflow — branch naming, Conventional Commits, PR process. Loads when committing, branching, releasing, or reviewing PRs."`

## Body conventions

The body is plain Markdown. Best practices:

- **Top-load** the most useful info — rules, syntax, examples. Claude may
  stop reading once it has what it needs.
- **Link** to references with relative paths — `references/commit-format.md`.
  Claude will Read those files only if it needs the depth.
- **Keep scripts out of the body** — list them and let Claude run them.
- A skill should be self-sufficient: don't depend on agents or settings.

## Example skill

```markdown
---
name: postgres-migrations
description: How we write, name, and roll out Postgres migrations in this repo. Load when authoring a migration, troubleshooting one, or reviewing one in a PR.
allowed-tools: Read, Edit, Write, Bash(npx prisma:*)
---

# Postgres Migrations

## File naming
`migrations/<UTC-timestamp>_<verb_subject>.sql` — e.g.
`20260301_120000_add_users_email_unique.sql`.

## Required parts
1. `BEGIN;` / `COMMIT;` wrapper
2. Forward DDL
3. A matching `down.sql` next to it for rollback

## Backfill rule
Backfills run in batches of 10k rows; never a single UPDATE without LIMIT.

## Reviewing
Check the [review checklist](references/migration-review.md) before approving.
```

## Triggering and invocation

- **Automatic:** Claude scans the skill list, decides based on `description`,
  and Reads the matching `SKILL.md`. From there it can pull `references/*` as
  needed.
- **Manual:** the user can ask "use the postgres-migrations skill" or load it
  via `/skills` (if your CLI exposes a skill picker).

## Skill vs. CLAUDE.md vs. Rule

| You want…                                        | Use          |
|--------------------------------------------------|--------------|
| Always-on project context (≤200 lines)           | `CLAUDE.md`  |
| Always-on context **only for certain files**     | `.claude/rules/<name>.md` with `paths:` frontmatter |
| Optional knowledge package, loaded when relevant | A skill      |
| One-shot prompt the user types                   | A slash command |
| Specialized persona with restricted tools        | A subagent   |

## Pitfalls

- Skills are **not auto-loaded** by file extension. If you want unconditional
  always-on context, use a rule with `paths:`, not a skill.
- The skill directory must be named exactly the same as the `name:` field.
- Scripts in `scripts/` are not auto-executed — Claude has to Bash them.
- A `description` ≤ 2 sentences is the sweet spot; long ones get truncated.
