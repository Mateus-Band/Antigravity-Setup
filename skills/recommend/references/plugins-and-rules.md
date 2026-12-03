# `AGENTS.md`, Rules, Workspace Skills & Plugins Reference

## 1. Harness Map (`AGENTS.md`)

Recommend creating `<workspace-root>/AGENTS.md` whenever missing or lacking exact commands. Keep it **short (30–50 lines)** as an index, not a wall of prose:

```markdown
# Project Name

Brief 1–2 line summary of what this repository does.

## Commands
- Install / env: `uv sync` (or `npm ci`)
- Test: `uv run pytest -q`
- Lint & format: `ruff check . && ruff format --check .`
- Typecheck: `mypy src/`

## Structure
- `src/` — core application logic
- `tests/` — test suite mirroring `src/`

## Invariants
- Never commit secrets or edit `.env*` files.
- Keep public API schemas backward-compatible; update tests alongside behavior changes.
```

*Cross-tool benefit*: `AGENTS.md` at the repo root is read automatically by `agy`, `claude`, and `codex`.

## 2. Rules (`.agents/rules/*.md` and `.agents/rules.json`)

- Use `rules/*.md` for longer modular constraints scoped to the workspace.
- **Limits**: `24,000` bytes per file; `20,000` tokens aggregate rules budget across global + workspace rules.
- Use `.agents/rules.json` (same `entries` / `inherits` / `exclude` structure as `skills.json`) to filter or include nested rule files.

## 3. Workspace Skills (`.agents/skills/<name>/SKILL.md`)

Recommend creating project-specific skills when the codebase shows repeated procedures:

| Codebase Signal | Skill Idea | Notes |
| --- | --- | --- |
| Database migrations (`alembic/`, `prisma/`, `migrations/`) | `create-migration` | Include validation/dry-run script in `scripts/` |
| API routes (`fastapi`, `express`, `routes/`) | `api-conventions` | Schema, error format, and OpenAPI checklist |
| Complex test fixtures (`tests/conftest.py`) | `add-test` | Concrete fixture recipe + exact `pytest` command |
| Release / changelog workflow | `release-check` | Version bump, changelog, and tag checks |

### Antigravity Skill Authoring Constraints
- Frontmatter fields: `name` (lowercase hyphenated, <= 64 chars) and `description` (<= 1,024 chars, starts with `"Use when..."`, includes explicit **negative triggers** like `"Don't use for..."`).
- **Limits**: Keep `SKILL.md` under 500 lines and well below `24,000` bytes; move heavy references into `references/` and repeatable shell logic into `scripts/` invoked as `bash scripts/<name>.sh`.
- All active skills share the **20,000-token** customization budget with custom agents and MCP tools.

## 4. Antigravity Plugins (`agy plugin`) & Headless Automation

- Manage plugins from CLI:
  ```bash
  agy plugin list --json
  agy plugin install <marketplace-name-or-git-url-or-local-path>
  agy plugin enable <name>
  agy plugin disable <name>
  ```
- Plugin bundle structure: `plugins/<name>/plugin.json` + optional `skills/`, `agents/`, `rules/AGENTS.md`, `hooks.json`, `mcp_config.json`.
- For non-interactive CI/pre-commit automation with `agy`:
  ```bash
  agy -p "Check staged changes for lint issues" --output-format stream-json
  ```
