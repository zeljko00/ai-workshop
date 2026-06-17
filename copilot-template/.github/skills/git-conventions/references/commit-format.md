# Conventional Commits Reference

## Format

```
<type>(<scope>): <description>

[optional body]

[optional footer(s)]
```

## Types

| Type | When to use |
|------|------------|
| `feat` | New feature for the user |
| `fix` | Bug fix |
| `docs` | Documentation only |
| `style` | Formatting, missing semicolons (no code change) |
| `refactor` | Code change that neither fixes nor adds |
| `perf` | Performance improvement |
| `test` | Adding or fixing tests |
| `build` | Build system or external dependencies |
| `ci` | CI/CD configuration |
| `chore` | Maintenance tasks |

## Rules

- Subject line: max 72 characters, imperative mood, no period
- Body: explain WHY, not WHAT (the diff shows what)
- Footer: `BREAKING CHANGE:` for breaking changes, `Refs: #123` for issue references

## Examples

```
feat(auth): add OAuth2 login with Google provider

Implement Google OAuth2 flow using passport-google-oauth20.
Users can now sign in with their Google accounts.

Refs: PROJ-456
```

```
fix(api): handle null response from upstream service

The payment gateway occasionally returns null instead of
an error object. Added defensive check with proper error mapping.

Fixes: PROJ-789
```
