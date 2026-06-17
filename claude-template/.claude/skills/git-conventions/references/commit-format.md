# Conventional Commits — Full Spec for This Project

## Structure

```
<type>(<scope>)!: <subject>
<blank line>
<body>
<blank line>
<footer(s)>
```

| Part      | Rule                                                                   |
|-----------|------------------------------------------------------------------------|
| `type`    | One of: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert` |
| `scope`   | Optional. Lowercase noun: package name, module, area (`auth`, `api`)   |
| `!`       | Optional. Marks a breaking change. Combine with `BREAKING CHANGE:` footer |
| `subject` | Imperative ("add", not "added"), max 72 chars, no trailing period      |
| `body`    | Hard-wrap at 72 chars. Explain **WHY**, not what — the diff shows what |
| `footer`  | `BREAKING CHANGE: <desc>`, `Refs: PROJ-123`, `Co-authored-by: …`        |

## Examples

```
feat(auth): add SSO sign-in via Okta

Replaces the legacy SAML flow. Tokens are now stored in httpOnly
cookies with SameSite=Lax so the existing CSRF guards still apply.

Refs: PROJ-2117
```

```
fix(api): handle empty pagination cursor

The /users endpoint returned 500 when `cursor=` was sent as an empty
string. Treat empty cursor as "first page" instead of an opaque token.

Refs: PROJ-2188
```

```
refactor(billing)!: rename `chargeUser` → `invoiceCustomer`

BREAKING CHANGE: external callers of POST /billing/charge must update
to POST /billing/invoice. The old route returns 410 Gone.
```
