---
applyTo: '**/*.py'
description: 'Python coding conventions and linting rules'
---

# Python Standards

<!-- Customize these rules for your project -->

- Use type hints on all function signatures
- Use `dataclasses` or `pydantic` for data models
- Follow PEP 8 with max line length 120
- Use `pytest` for tests (not `unittest`)
- Use `ruff` for linting: `ruff check .`
- Import order: stdlib, third-party, local (enforced by isort)
- Use f-strings for string formatting (not .format() or %)
- All public functions must have docstrings (Google style)
