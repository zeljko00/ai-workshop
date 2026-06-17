---
name: opencode-skills
description: Complete reference for creating OpenCode agent skills — bundled instruction packages with reference docs, scripts, and examples that load on-demand. Load when creating or editing skills.
---

# Creating OpenCode Skills

## File Location

- Project: `.opencode/skills/<dirname>/SKILL.md` (directory name = skill name)
- Global: `~/.config/opencode/skills/<dirname>/SKILL.md`
- Cross-tool compat: also discovered from `.claude/skills/` and `.agents/skills/`

## Directory Structure

```
.opencode/skills/<skill-name>/
├── SKILL.md                    # REQUIRED — skill definition with frontmatter
├── references/                 # Optional — reference docs, specs, examples
│   ├── api-spec.md
│   └── format-guide.md
├── scripts/                    # Optional — helper scripts the agent can run
│   ├── validate.sh
│   └── generate.py
└── examples/                   # Optional — example files for the agent to reference
    ├── good-example.ts
    └── bad-example.ts
```

## YAML Frontmatter Schema

```yaml
---
# REQUIRED
name: my-skill-name              # Must match directory name. 1-64 chars, lowercase + hyphens.
description: >-                  # 10-1024 chars. Critical for discovery — this is how OpenCode
  Detailed description of what   # decides when to auto-load this skill. Be specific about
  this skill does and when to    # WHEN this skill should be used.
  use it.

# OPTIONAL
allowed-tools:                   # Restrict which tools agents can use within this skill context
  - read
  - grep
  - bash
license: MIT                     # SPDX license identifier
---
```

## How Skills Are Loaded (3 levels)

1. **Discovery** — OpenCode reads `name` + `description` from ALL skills at startup (lightweight)
2. **Instructions** — When a request matches the description, the agent calls the `skill` tool to load the full SKILL.md body
3. **Assets** — The agent can then read files from `references/`, `scripts/`, `examples/` as needed

Only Level 1 happens automatically. Levels 2 and 3 are on-demand, saving context window space.

## SKILL.md Body

Everything after the `---` closing fence is the skill content. This is injected into the agent's context when the skill is loaded.

```markdown
---
name: code-review-standards
description: Team code review standards, checklist, and quality gates. Load when reviewing code, creating review comments, or discussing code quality.
---

# Code Review Standards

## Quality Gates
- All tests pass
- No new linting errors
- Coverage doesn't decrease
...
```

## The description Field is Critical

The description determines when OpenCode auto-discovers and loads the skill. Write it as if answering "when should this skill be activated?"

**Good descriptions:**
```yaml
description: >-
  Enforces team git workflow — branch naming, conventional commits, PR templates,
  and release tagging. Use when working with git commits, branches, or releases.
```

```yaml
description: >-
  API design patterns for REST endpoints — naming conventions, error formats,
  pagination, versioning. Load when creating or modifying API routes.
```

**Bad descriptions:**
```yaml
description: "Git stuff"              # Too vague — won't match specific requests
description: "Team standards"         # Too generic — could match anything
```

## Using References and Scripts

The agent accesses bundled files using the `read` tool:

```markdown
For the full commit format specification, see `references/commit-format.md`.
To validate branch names, run `scripts/check-branch-name.sh`.
```

## Complete Example

```
.opencode/skills/api-design/
├── SKILL.md
├── references/
│   ├── error-format.md
│   └── pagination-spec.md
└── examples/
    ├── good-endpoint.ts
    └── bad-endpoint.ts
```

```yaml
---
name: api-design
description: >-
  REST API design patterns — endpoint naming, error response format, pagination,
  versioning, and validation. Load when creating new API routes, reviewing API
  changes, or designing API contracts.
---

# API Design Standards

## Endpoint Naming
- Use plural nouns: `/users`, `/orders`
- Nest for relationships: `/users/:id/orders`
...

## Error Format
See `references/error-format.md` for the standard error response schema.

## Examples
See `examples/good-endpoint.ts` for a well-structured endpoint.
```

## Usage

- Skills auto-discover based on description matching
- Users can invoke directly: mention the skill name in conversation
- Agent calls: built-in `skill` tool loads SKILL.md content into context
