# Conventional Commits Reference

Format: `<type>(<scope>): <description>` + optional body + optional footer

| Type | When | Version Bump |
|------|------|-------------|
| `feat` | New user feature | Minor |
| `fix` | Bug fix | Patch |
| `docs` | Documentation only | None |
| `style` | Formatting, no logic | None |
| `refactor` | Code change, same behavior | None |
| `perf` | Performance improvement | Patch |
| `test` | Adding/fixing tests | None |
| `build` | Build system / deps | None |
| `ci` | CI config | None |
| `chore` | Other (tooling, etc.) | None |

Rules: subject max 72 chars, imperative mood, no period, body explains WHY.
Breaking changes: `feat(api)!: ...` + `BREAKING CHANGE:` footer.
Issue refs: `Closes #123` or `Refs: PROJ-456`

Examples:
```
feat(auth): add OAuth2 login with Google
fix(api): handle null response from payment gateway
refactor(db): extract query builder into separate module
```
