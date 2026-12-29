---
paths:
  - "**/*.py"
---

# CODE STANDARDS — Python

> Source of truth: `/srv/projects/sityos-agents/global/rules/python.md`, symlinked to `~/.claude/rules/` by `install-sityos-agents.sh profile --link-claude-md`. Edit it in the repo.

### Python
- PEP8 · formatter/linter per project (ruff, or Black + isort) · mypy where configured
- Mandatory type hints (`from __future__ import annotations`)
- FastAPI: Pydantic v2 for validation, async handlers by default
- Explicit error handling: never `except Exception` without logging
