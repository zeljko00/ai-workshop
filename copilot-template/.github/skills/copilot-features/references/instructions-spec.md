# Custom Instructions — Complete Specification

## Two Types of Instructions

### 1. Repository-Wide Instructions

**File:** `.github/copilot-instructions.md`
**Format:** Plain Markdown (no YAML frontmatter)
**Activation:** Automatically included in EVERY Copilot interaction for this repo
**Supported by:** All platforms (VS Code, CCA, CLI, JetBrains, Visual Studio, Xcode, Eclipse)

This is the most important customization file. It's always attached to the system prompt.

### 2. Path-Specific Instructions

**Files:** `.github/instructions/*.instructions.md`
**Format:** Markdown with YAML frontmatter containing `applyTo` glob
**Activation:** Automatically included when Copilot is working on files matching the glob
**Supported by:** VS Code, CCA, CLI, JetBrains, Visual Studio (NOT Xcode, Eclipse)

## Path-Specific Instructions — YAML Frontmatter

```yaml
---
name: 'Python Standards'           # Optional: display name
description: 'Coding conventions for Python files'  # Optional but recommended
applyTo: '**/*.py'                 # REQUIRED: glob pattern for when to apply
excludeAgent: 'code-review'       # Optional: exclude from specific agent types
---
```

### Frontmatter Properties

| Property | Type | Required? | Description |
|----------|------|-----------|-------------|
| `applyTo` | glob string | **Yes** | File pattern that triggers these instructions |
| `name` | string | No | Display name for the instruction set |
| `description` | string | No (recommended) | What these instructions cover |
| `excludeAgent` | string | No | Exclude from `"code-review"` or `"coding-agent"` on GitHub.com |

**CRITICAL:** If `applyTo` is missing, the instructions file will NOT be applied automatically.

The `excludeAgent` property (2025 addition) prevents instructions from being applied to specific agent types on GitHub.com. Use it when instructions are relevant for interactive coding but not for automated code review, or vice versa.

### applyTo Glob Patterns

| Pattern | Matches |
|---------|---------|
| `**/*.py` | All Python files anywhere in the repo |
| `**/*.ts` | All TypeScript files |
| `**/*.{ts,tsx}` | TypeScript and TSX files |
| `**/test/**` | Any file under any `test/` directory |
| `**/safety/**` | Any file under any `safety/` directory |
| `src/**/*.cs` | C# files only under `src/` |
| `*.md` | Markdown files in root only |
| `**/*.md` | Markdown files anywhere |
| `Dockerfile*` | Dockerfile and Dockerfile.* in root |
| `**/{Dockerfile,docker-compose*}` | Docker files anywhere |
| `**` | All files (universal match) |

## How Instructions Are Combined

When both types exist:
- `copilot-instructions.md` is **always** included
- Matching `*.instructions.md` files are **also** included (additive)
- They do NOT override each other — both are sent to the model together
- When conflicts exist between instructions, resolution is **non-deterministic**
- The model sees all applicable instructions as context

### Priority when multiple sources provide instructions:
1. **Personal instructions** (user-level) — highest weight
2. **Repository instructions** — medium weight
3. **Organization instructions** — lowest weight

For the Copilot CLI specifically, instructions at the git root are treated as "primary instructions" (higher weight), while instructions from other locations are "additional instructions."

## Instruction Body Content

The Markdown body contains the actual instructions. Best practices:

### Structure
- Use headings to organize by topic
- Use bullet points for scannable lists
- Keep individual instructions short and imperative
- Separate different concerns into distinct sections

### Writing Style
- **Imperative mood:** "Use TypeScript" not "You should use TypeScript"
- **Specific:** "Run `npm test` before committing" not "Test your code"
- **Include exact commands:** Don't assume the agent knows your build system
- **Document pitfalls:** "NEVER use `rm -rf /` in scripts"
- **Be concise:** Each instruction should be 1-2 sentences

### Tool References
In instruction bodies, you can reference tools using `#tool:<tool-name>` syntax:
```markdown
When searching for code patterns, use #tool:search with specific function names.
```

### File References
Use relative Markdown links to reference other files:
```markdown
Follow the patterns described in [architecture.md](../docs/architecture.md).
```

## What to Include in copilot-instructions.md

### Essential Sections

1. **Project Overview** — What the project does, its architecture
2. **Tech Stack** — Languages, frameworks, versions
3. **Build & Test Commands** — Exact CLI invocations
4. **Coding Conventions** — Naming, formatting, patterns
5. **File Structure** — Where things live and why
6. **Common Pitfalls** — Known issues, workarounds
7. **Security Requirements** — Auth patterns, data handling rules

### Example Structure

```markdown
# Project: MyApp

## Architecture
This is a monorepo with a React frontend (`/web`) and Express backend (`/api`).

## Build & Test
- Install: `npm ci` (not `npm install`)
- Test: `npm test -- --coverage`
- Lint: `npm run lint`
- Build: `npm run build`
- Dev server: `npm run dev` (starts both frontend and backend)

## Coding Standards
- Use TypeScript for all new code
- Use functional components with hooks (no class components)
- All API endpoints must have input validation using zod
- Error responses follow RFC 7807 Problem Details format

## File Structure
- `/web/src/components/` — React components (one per file)
- `/web/src/hooks/` — Custom React hooks
- `/api/src/routes/` — Express route handlers
- `/api/src/services/` — Business logic (no Express dependencies)
- `/shared/types/` — Shared TypeScript interfaces

## Pitfalls
- NEVER use `any` type — use `unknown` and narrow
- The test database resets between suites — don't depend on insertion order
- `npm run build` must succeed before pushing (CI will reject otherwise)
```

## What to Include in Path-Specific Instructions

Focus on rules specific to that file type:

### Example: Python Instructions

```yaml
---
applyTo: '**/*.py'
description: 'Python coding conventions and linting rules'
---
# Python Coding Standards

- Use type hints on all function signatures
- Use `dataclasses` or `pydantic` for data models
- Follow PEP 8 with max line length 120
- Use `pytest` for tests (not `unittest`)
- Use `ruff` for linting: `ruff check .`
- Import order: stdlib, third-party, local (enforced by isort)
- Use f-strings for string formatting (not .format() or %)
- All public functions must have docstrings (Google style)
```

### Example: Safety-Critical Code Instructions

```yaml
---
applyTo: '**/safety/**'
description: 'MISRA C and ISO 26262 compliance rules for safety-critical code'
excludeAgent: 'code-review'
---
# Safety-Critical Code Standards

- MISRA C compliance is required for all code in this directory
- Every function must have pre/post conditions documented
- No dynamic memory allocation after initialization
- All error paths must be explicitly handled (no silent failures)
- Code coverage must be ≥95% with MC/DC coverage
- All changes require peer review from safety-certified engineer
```

## Instructions for Code Review

Instructions also guide Copilot code review on GitHub.com. Effective review instructions:

```markdown
## Code Review Focus Areas

### Critical Issues (must fix)
- Hardcoded secrets, API keys, or credentials
- SQL injection or XSS vulnerabilities
- Missing input validation on public endpoints

### Important (should fix)
- Missing error handling in async operations
- Functions longer than 50 lines
- Missing TypeScript types (no `any`)

### Nice to Have
- Consistent naming conventions
- JSDoc on exported functions
```

## Organization-Level Instructions

Organization owners can set instructions that apply across all repos:
- **Location:** Organization Settings > Copilot > Custom Instructions
- **Supported by:** CCA, Code Review on GitHub.com
- **Override:** Repo-level instructions take precedence over org-level

## AGENTS.md and Compatibility Files

VS Code and CLI recognize several convention files as additional instruction sources:

| File | Location | VS Code Setting | Cross-Tool |
|------|----------|----------------|------------|
| `AGENTS.md` | Root or any subfolder | `chat.useAgentsMdFile` (root), `chat.useNestedAgentsMdFiles` (nested) | ✅ OpenAI standard |
| `CLAUDE.md` | Root or `.claude/CLAUDE.md` | `chat.useClaudeMdFile` | ✅ Claude Code |
| `GEMINI.md` | Root only | — | ✅ Gemini |
| `CLAUDE.local.md` | Root | — | ❌ Not committed |

All of these coexist with `copilot-instructions.md` — contents are combined additively.

### AGENTS.md specifics
- Root-level `AGENTS.md` works like `copilot-instructions.md`
- Subfolder `AGENTS.md` files apply to that folder's contents (monorepo support)
- The nearest file in the directory tree takes precedence
- **Note:** VS Code bug #271489 caused only root-level files to be read; the CCA follows the nested spec correctly

### Claude-format rules
VS Code also reads from `.claude/rules/` directory. These use a `paths` property (array of globs) instead of `applyTo`.

## CLI-Specific Features

The Copilot CLI has additional instruction sources:

| Source | Location | Scope |
|--------|----------|-------|
| Personal instructions | `$HOME/.copilot/copilot-instructions.md` | All repos |
| Env var | `COPILOT_CUSTOM_INSTRUCTIONS_DIRS` | Configurable directories |
| Git root | `.github/copilot-instructions.md` | Current repo |

Instructions at the git root are "primary instructions" (higher weight). Other locations provide "additional instructions."

## Auto-Generation

VS Code can generate instructions automatically:
- Command: `Chat: Generate Chat Instructions` or `/init` slash command
- Analyzes project structure, existing conventions, and coding patterns
- Creates a draft `copilot-instructions.md`
- Always review and refine the generated output

## Performance Tips

- Keep `copilot-instructions.md` under ~1,000 lines
- Split language-specific rules into separate `*.instructions.md` files
- Be specific but not verbose — instructions are added to every prompt
- Test iteratively: add instructions, see results, refine
- Use the References list in chat to verify instructions are being applied
