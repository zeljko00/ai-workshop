# Project Instructions for Claude Code

<!--
  CLAUDE.md is Claude Code's always-on project context. It's loaded automatically at
  session start, prepended to every conversation. The discovery order is:
    /etc/claude-code/CLAUDE.md        (managed, org-wide)
    ~/.claude/CLAUDE.md               (your user defaults)
    ./CLAUDE.md                       (this file — shared via git)
    ./CLAUDE.local.md                 (personal overrides — gitignored)

  Tip: Run `/init` inside Claude Code to auto-generate the first draft, then refine.
  Tip: Keep it imperative ("Use X") and concise — every line costs context tokens.
  Tip: For long-lived per-language rules, prefer `.claude/rules/<name>.md` with a
       `paths:` frontmatter so they only load when matching files are touched.
-->

## Overview

<!-- What does this project do? One or two sentences. -->

## Tech Stack

<!-- Languages, frameworks, runtime, database, package manager -->

## Build & Run

<!-- The commands a new contributor needs on day one -->
- Install: `npm ci`
- Dev:     `npm run dev`
- Test:    `npm test`
- Lint:    `npm run lint`
- Build:   `npm run build`

## Project Structure

<!-- Key directories and what lives in them — Claude will read this before exploring -->

## Conventions

<!-- Coding standards, naming, error-handling style, what NOT to do -->

## Things to Know

<!-- Non-obvious constraints, common pitfalls, gotchas that bite newcomers -->
