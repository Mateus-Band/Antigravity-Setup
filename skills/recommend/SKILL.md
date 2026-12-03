---
name: recommend
description: >-
  Use when analyzing a workspace to audit global skills for .agents/skills.json
  exclude filtering and recommend tailored Antigravity (agy) automations
  (AGENTS.md, hooks, skills, subagents, MCP servers, plugins).
  Don't use for directly implementing features, refactoring code, or editing ~/.local/share/omakub/.
---

# Antigravity Setup Recommender

Analyze a workspace and recommend high-signal Antigravity (`agy`) harness automations plus a tailored `.agents/skills.json` `exclude` list.

**Read-only by default.** Inspect the codebase and output recommendations with copy-paste-ready configs. Do NOT create or modify files in the workspace unless the user explicitly asks to apply selected recommendations afterward.

## Output Rules

- **Audit global skills first**: Always identify irrelevant global skill groups and conflicts so the workspace stays within the 20,000-token customization budget.
- **Top 1–2 per category**: Surface only the 1–2 highest-value recommendations per relevant category; skip categories that do not apply.
- **Single-category focus**: If the user asks about only one category (e.g., only hooks or only `skills.json`), provide 3–5 focused options for that category.
- **Exact Antigravity contracts**: Use `.agents/`, `AGENTS.md`, `hooks.json` (`run_command`, `edit_file`, `write_file`, `read_file`), and `.agents/agents/*.md` (`read_file`, `edit_file`, `write_file`, `run_command`, `send_message`). Never use Claude-only syntax or invented skill names.

## Workflow

### Phase 1: Workspace & Global Inventory Scan

Run the read-only scanner via `bash` (resolve `scripts/scan-workspace.sh` relative to this `SKILL.md` directory):

```bash
bash scripts/scan-workspace.sh .
```

If invoked from outside the plugin directory, pass the full path to `scripts/scan-workspace.sh` and the workspace path as `$1`. Read key manifests (`pyproject.toml`, `package.json`, existing `AGENTS.md`, `.agents/skills.json`, `.agents/hooks.json`) if deeper inspection is needed.

### Phase 2: Global Skills Hygiene & `.agents/skills.json` `exclude` Audit

Read [references/skills-exclude.md](references/skills-exclude.md) before classifying skills.

1. Review the **exact** folder names listed under `GLOBAL SKILLS (~/.gemini/config/skills)` from Phase 1.
2. Group them by domain (e.g., GCP/BigQuery/Dataform, Scientific/ML/Academic, OS/Desktop/Omabuntu, Document/Media, Process/Style tensions such as `using-superpowers` vs `ponytail`).
3. Exclude domain groups that do not match the workspace profile, plus any conflicting workflow skills the user does not want active in this project.
4. Emit a ready-to-paste `.agents/skills.json` using **exact folder names only** (Antigravity does not support `*` wildcards in `exclude`).
5. Warn immediately if `HOME / CLI-ONLY SKILLS CHECK` reports skills inside `~/.gemini/skills/` or `~/.gemini/antigravity-cli/skills/`, because CLI-only skill folders override and bypass manifest `exclude` rules.
6. Include verification steps: `/skills reload` followed by `/skills` in `agy` CLI (or **Settings → Projects → [project] → Customizations** in Antigravity App).

### Phase 3: Tailored Automations (Top 1–2 per Relevant Category)

Consult the relevant reference doc for each category that fits the codebase signals:

| Category | When Relevant | Reference |
| --- | --- | --- |
| **`AGENTS.md`** | Missing or missing exact test/lint/build commands & invariants | [references/plugins-and-rules.md](references/plugins-and-rules.md) |
| **Hooks (`.agents/hooks.json`)** | Linters/formatters (`ruff`, `eslint`, `prettier`, `gofmt`), typecheckers (`tsc`, `mypy`), test suites, `.env*` / lockfiles | [references/hooks-patterns.md](references/hooks-patterns.md) |
| **Workspace Skills** | Repeated project procedures, domain guardrails, `/skill-name` templates | [references/plugins-and-rules.md](references/plugins-and-rules.md) |
| **Custom Subagents** | Large repo (>500 files), auth/PII/security paths, APIs, UI, low test coverage | [references/subagent-templates.md](references/subagent-templates.md) |
| **MCP Servers & Plugins** | Framework docs lookup, browser/E2E UI, DBs, issue trackers, bundle plugins | [references/mcp-servers.md](references/mcp-servers.md), [references/plugins-and-rules.md](references/plugins-and-rules.md) |

### Phase 4: Output Recommendations Report

Present the findings in this structure (omit sections that do not apply):

```markdown
## Antigravity Workspace Setup Recommendations

### Codebase & Harness Profile
- **Stack / Runtime**: [detected languages, frameworks, test & lint tools]
- **Existing Harness**: [AGENTS.md status, .agents/ contents, global plugins & MCP]
- **Global Skills**: [N] found in `~/.gemini/config/skills/` ([M] recommended to exclude here)

---

### 1. Skills Hygiene (`.agents/skills.json` — `exclude`)
**Why**: Keeps only project-relevant skills active and preserves the 20,000-token customization budget.
- **Excluded groups**: [list domains excluded and why]
- **Active conflict check**: [note e.g. `using-superpowers` vs `ponytail` if both remain]

```json
{
  "exclude": [
    "exact-skill-folder-name"
  ]
}
```
**Verify**: Run `/skills reload` then `/skills` in `agy`.

---

### 2. `AGENTS.md` (Harness Entry Point)
[Only if missing or lacking test/lint/invariants; provide concise 20–40 line starter]

---

### 3. Lifecycle Hooks (`.agents/hooks.json`)
[Top 1–2 hooks with exact Antigravity schema]

---

### 4. Workspace Skills (`.agents/skills/`)
[Top 1–2 project skills with Antigravity frontmatter]

---

### 5. Custom Subagents (`.agents/agents/`)
[Top 1–2 subagents using valid Antigravity tool names]

---

### 6. MCP Servers & Plugins
[Top 1–2 missing MCPs (`mcp_config.json`) or plugins (`agy plugin install`); note globals already active]

---

**Want more?** Ask for 3–5 extra options in any category (e.g., hooks, subagents, or MCPs).
**Want me to apply any of these?** Tell me which items to write (e.g., "apply `.agents/skills.json` and `AGENTS.md`") and I will create them.
```
