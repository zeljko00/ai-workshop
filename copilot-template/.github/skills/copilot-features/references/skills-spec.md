# Agent Skills — Complete Specification

## Overview

Agent Skills are self-contained folders of instructions, scripts, and resources that Copilot can load when relevant. Unlike instructions (always-on guidelines), skills enable **specialized capabilities** with bundled assets. They follow the open [agentskills.io](https://agentskills.io) standard.

**Supported by:** VS Code (agent mode + chat), Copilot CLI (terminal), CCA (automated tasks) — NOT JetBrains, Visual Studio, Xcode, or Eclipse.

## Directory Structure

```
.github/skills/<skill-name>/
├── SKILL.md              # Required: always uppercase, always this exact name
├── references/           # Optional: reference docs, standards
├── scripts/              # Optional: helper scripts
├── examples/             # Optional: example code/configs
├── templates/            # Optional: template files
├── sample_codes/         # Optional: sample implementations
└── assets/               # Optional: other bundled resources
```

### Rules
- Each skill MUST have its own directory
- The directory MUST contain a `SKILL.md` file (uppercase, exact name)
- The `name` field in SKILL.md frontmatter **MUST match** the parent directory name
- All additional files/folders are auto-discovered as bundled assets
- Folder names must be lowercase with hyphens, using forward slashes regardless of OS
- Individual asset files should be under **5MB**

## SKILL.md Format

```yaml
---
name: my-skill
description: 'What this skill does and when to use it — also acts as search index for discovery'
---

# Skill Instructions

Your detailed instructions, guidelines, and examples...
```

### Frontmatter Properties

| Property | Type | Required? | Constraints | Description |
|----------|------|-----------|-------------|-------------|
| `name` | string | **Yes** | Lowercase with hyphens, **1–64 chars**, must match folder name | Unique identifier |
| `description` | string | **Yes** | **10–1,024 chars** | What the skill does and when to use it. Acts as search index for discovery. |
| `user-invokable` | boolean | No | Default: `true` | Whether the skill appears in the `/` slash command menu |
| `disable-model-invocation` | boolean | No | Default: `false` | If `true`, skill can ONLY be invoked via slash command, never auto-loaded |
| `allowed-tools` | string[] | No | Tool alias names | Restricts which tools the agent can use within skill scope |
| `license` | string | No | SPDX identifier | License for the skill (e.g., `MIT`, `Apache-2.0`) |
| `argument-hint` | string | No | — | Hint text for slash command invocation |

### Controlling Invocation

| `user-invokable` | `disable-model-invocation` | Behavior |
|-------------------|---------------------------|----------|
| `true` (default) | `false` (default) | Appears in `/` menu AND auto-loaded when relevant |
| `true` | `true` | Only appears in `/` menu, never auto-loaded |
| `false` | `false` | Only auto-loaded, never in `/` menu (background knowledge) |
| `false` | `true` | Effectively disabled |

## Progressive Loading (3 Levels)

Skills use progressive disclosure to minimize context consumption:

### Level 1: Discovery
- Copilot always reads the `name` and `description` from all SKILL.md frontmatter
- This is lightweight metadata — helps Copilot decide which skills are relevant
- Happens for every interaction across all installed skills

### Level 2: Instructions
- When a request matches a skill's description, Copilot loads the SKILL.md body
- The full instructions become available in context
- Triggered by relevance matching or explicit `/skill-name` invocation

### Level 3: Assets (Resources)
- Copilot can read bundled files (references, scripts, examples) as needed
- Only loaded when the instructions explicitly reference them
- This keeps context efficient even with many skills installed

**Architectural implication:** SKILL.md files should contain **minimal essential instructions** in the body. Put detailed references, examples, and scripts in separate files that load only on demand at Level 3.

## Skill Body Content

The Markdown body should include:

### Clear Instructions
```markdown
# ISO Compliance Checker

When checking code for ISO 26262 compliance:

1. Read the relevant standard section from `references/`
2. Compare the code against the requirements
3. Generate a compliance report with:
   - Requirement ID
   - Status (compliant / non-compliant / partial)
   - Evidence (specific code reference)
   - Remediation steps if needed
```

### Reference to Bundled Assets
```markdown
## Available References
- Standard requirements: `references/iso-26262-part6.md`
- Compliance checklist: `references/checklist.md`
- Example report: `examples/sample-report.md`

## Helper Scripts
- Run compliance scan: `scripts/scan-compliance.sh`
- Generate report template: `scripts/gen-report.py`
```

## Invoking Skills

### Via Slash Command
```
/my-skill [optional additional context]
```
Example: `/iso-compliance for the motor controller module`

### Auto-Loading
When a user's request semantically matches a skill's description, Copilot automatically loads it. For example, if a skill's description mentions "ISO compliance checking" and the user asks "check this code for ISO compliance", the skill is loaded.

### Via CLI
The Copilot CLI provides dedicated skill management commands:
- `/skills list` — List all available skills
- `/skills info <name>` — Show skill details
- `/skill-name` — Direct invocation via slash command

### From the Configure Menu
In VS Code: Type `/skills` in chat to open the Configure Skills menu.

## Referencing Skills from Agents and Prompts

Skills have two loading mechanisms: **auto-discovery** (probabilistic) and **explicit markdown links** (deterministic). Choose based on whether you need guaranteed loading.

### Auto-Discovery (Let Copilot Decide)

Copilot matches the user's request against skill `description` fields and loads matching skills automatically via progressive loading (Level 1 → 2 → 3). No explicit reference needed in the agent or prompt.

**When to use:** The skill is general-purpose and should only load when contextually relevant.

**What to do:** Write a descriptive, keyword-rich `description` in the SKILL.md frontmatter and let Copilot handle it.

### Explicit Markdown Links (Guaranteed Loading)

Use standard markdown links in the agent or prompt body to force a skill's files into context at runtime. This bypasses auto-discovery — the linked files are **always** loaded when the agent or prompt is active.

**When to use:** The agent is purpose-built for a specific skill and must always have it loaded (e.g., `chip-cdd-writer` always needs `cobradoc-xml`).

**Syntax in agents** (from `.github/agents/`):
```markdown
Load the [CobraDoc XML skill](../skills/cobradoc-xml/SKILL.md) for formatting rules:
- [CDD content rules](../skills/cobradoc-xml/references/cdd-content-rules.md)
- [XML format rules](../skills/cobradoc-xml/references/xml-format-rules.md)
```

**Syntax in prompts** (from `.github/prompts/`):
```markdown
The normative rule source is the [CobraDoc XML skill](../skills/cobradoc-xml/SKILL.md):
- [CDD content rules](../skills/cobradoc-xml/references/cdd-content-rules.md)
- [XML format rules](../skills/cobradoc-xml/references/xml-format-rules.md)
```

Both use relative paths from their directory (`../skills/...` since agents and prompts are siblings of `skills/`).

### Common Mistake: Backtick-Quoted Paths

Backtick-quoted paths like `` `skills/cobradoc-xml/` `` are **just code formatting** — they do NOT trigger Copilot's file-loading mechanism. The model may or may not interpret them as a hint to read those files, making this unreliable.

| Pattern | Loads file into context? | Reliable? |
|---------|------------------------|-----------|
| `[Link text](../skills/my-skill/SKILL.md)` | **Yes** — Copilot loads at runtime | **Yes** |
| `` `skills/my-skill/` `` | **No** — just text formatting | **No** |
| Auto-discovery via `description` match | **Yes** — when matched | **Probabilistic** |

### Decision Guide

| Goal | Approach |
|------|----------|
| Skill should **always** load with a specific agent | Markdown link in agent body |
| Skill should **always** load with a specific prompt | Markdown link in prompt body |
| Skill should load **when relevant** across any interaction | Good `description` + auto-discovery |
| Reference a specific asset file from a skill | Markdown link to the asset file |
| Reference a tool | `#tool:<tool-name>` syntax (not a markdown link) |

## Skill File Locations

| Scope | Paths | Shared? |
|-------|-------|---------|
| Project | `.github/skills/<n>/` | ✅ Via repo |
| Project (alt) | `.claude/skills/<n>/` | ✅ Claude Code compatible |
| Project (alt) | `.agents/skills/<n>/` | ✅ Cross-tool compatible |
| Personal | `~/.copilot/skills/<n>/` | ❌ Personal |
| Personal (alt) | `~/.claude/skills/<n>/` | ❌ Personal |
| Personal (alt) | `~/.agents/skills/<n>/` | ❌ Personal |
| Custom | Configurable via `chat.agentSkillsLocations` VS Code setting | ❌ Personal |
| Org/Enterprise | Not yet available (documented as "coming soon") | — |

## Examples

### Simple: Project Onboarding

```
.github/skills/project-onboarding/
└── SKILL.md
```

```yaml
---
name: project-onboarding
description: 'Helps new developers get set up with this project — installation, configuration, first contribution workflow'
---

# Project Onboarding Guide

When helping a new developer get started:

1. Walk them through the README.md setup instructions
2. Verify they have the required tools installed:
   - Node.js >= 20
   - Docker Desktop
   - Git with SSH keys configured
3. Help them run `npm ci && npm run dev` successfully
4. Explain the folder structure and where to add new features
5. Walk through creating their first PR using our branch naming convention
```

### Complex: Documentation Skill with Assets

```
.github/skills/microsoft-docs/
├── SKILL.md
├── references/
│   ├── api-style-guide.md
│   └── markdown-conventions.md
├── sample_codes/
│   ├── api-doc-example.md
│   └── tutorial-example.md
└── assets/
    └── doc-template.md
```

```yaml
---
name: microsoft-docs
description: 'Creates documentation following Microsoft documentation standards. Includes templates, style guides, and examples for API docs, tutorials, and conceptual articles.'
license: MIT
---

# Microsoft Documentation Skill

## When to Use
Invoke this skill when creating or reviewing documentation.

## Style Guide
Follow the rules in `references/api-style-guide.md` for:
- Sentence-case headings
- Active voice
- Second person ("you")
- Present tense

## Templates
Use `assets/doc-template.md` as the starting structure for new articles.

## Examples
See `sample_codes/` for complete examples of:
- API reference documentation
- Step-by-step tutorials

## Process
1. Determine the document type (API ref, tutorial, conceptual)
2. Load the appropriate template from `assets/`
3. Follow the style guide from `references/`
4. Structure content with proper heading hierarchy
5. Include code examples where relevant
```

### Skill with Tool Restrictions

```yaml
---
name: code-analyzer
description: 'Analyzes code quality metrics without making any changes — read-only analysis with reports'
allowed-tools: ['read', 'search']
---

# Code Analyzer

This skill performs read-only analysis. It CANNOT modify files.

## Analysis Types
- Cyclomatic complexity
- Code duplication
- Dependency analysis
- Test coverage gaps

## Output
Generate a Markdown report with findings organized by severity.
```

### Skill with Scripts

```
.github/skills/database-migration/
├── SKILL.md
├── scripts/
│   ├── check-migration-status.sh
│   └── generate-migration.py
└── references/
    └── migration-patterns.md
```

```yaml
---
name: database-migration
description: 'Assists with database schema migrations — generating migration files, checking status, and validating compatibility'
---

# Database Migration Skill

## Check Current Status
Run `scripts/check-migration-status.sh` to see pending migrations.

## Generate New Migration
Use `scripts/generate-migration.py --name <migration-name>` to scaffold a new migration file.

## Patterns
See `references/migration-patterns.md` for approved migration patterns:
- Column additions (always nullable first, then backfill, then add constraint)
- Index creation (always CONCURRENTLY)
- Table renames (use view-based approach)

## Rules
- Never drop columns in the same release they're deprecated
- Always include a rollback migration
- Test migrations against a copy of production data
```

## Best Practices

1. **Descriptive names and descriptions** — This is how Copilot decides to load your skill at Level 1
2. **Self-contained** — Include everything the skill needs in its directory
3. **Progressive** — Put summary in SKILL.md body, details in references/ (respects Level 2 vs Level 3 loading)
4. **Actionable** — Include specific steps, not just theory
5. **Include examples** — Show what good output looks like in sample_codes/
6. **Keep SKILL.md focused** — Use bundled assets for lengthy reference material
7. **Use allowed-tools** — Restrict tool access when the skill should be read-only or limited
8. **Test with CLI** — Use `/skills list` and `/skills info` to verify discovery works
