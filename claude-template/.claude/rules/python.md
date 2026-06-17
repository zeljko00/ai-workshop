---
paths:
  - "**/*.py"
  - "**/pyproject.toml"
  - "**/requirements*.txt"
---

# Python conventions

Loaded only when Python files are in scope — keeps CLAUDE.md lean for other stacks.

## Style
- Format with `ruff format` (not Black, not autopep8). Lint with `ruff check`.
- Type-hint every public function. `from __future__ import annotations` at the top of every module.
- Prefer `pathlib.Path` over `os.path`.
- Dataclasses or Pydantic models over plain dicts for structured data.

## Testing
- `pytest` only. Test files mirror the package layout under `tests/`.
- Fixtures live in `conftest.py` at the *narrowest* scope that works.
- `pytest -q --tb=short` is the canonical local invocation.

## Dependencies
- Pinned via `pyproject.toml` + `uv lock`. Do NOT edit `uv.lock` by hand.
- Add new deps with `uv add <pkg>`; dev-only deps with `uv add --dev <pkg>`.
