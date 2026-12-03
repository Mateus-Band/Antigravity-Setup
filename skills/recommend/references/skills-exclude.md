# Skills Hygiene & `.agents/skills.json` `exclude` Guide

Antigravity shares a **20,000-token customization budget** across all active skills, custom subagents, workflows, and MCP tools. Every active skill counts its name, path, and `description` on every turn. Keeping irrelevant domain skills loaded dilutes routing and risks evicting useful descriptions.

## `.agents/skills.json` Schema

Place `skills.json` inside `<workspace-root>/.agents/skills.json`:

```json
{
  "exclude": [
    "bigquery-sql",
    "dbt-bigquery"
  ],
  "entries": [
    {
      "path": "tools/agent-skills",
      "exclude": ["experimental-skill"]
    }
  ],
  "inherits": [
    {
      "path": "/absolute/path/to/shared/skills.json",
      "include_only": ["shared-linter"],
      "exclude": ["deprecated-skill"]
    }
  ]
}
```

### Critical Rules (Verify Before Generating)

1. **Exact folder names only**: `exclude` matches folder names (or relative paths like `database/migrate-schema`). **Wildcards are NOT supported** (`bigquery-*` will not match `bigquery-sql`). Always copy exact names from `scan-workspace.sh` output.
2. **Top-level `exclude` scope**: Filters matching skills across **all** discovered locations for that workspace, including global `~/.gemini/config/skills/`.
3. **CLI-only exception**: In `agy` CLI, skills placed in `~/.gemini/skills/` or `~/.gemini/antigravity-cli/skills/` take priority and **ignore** manifest `exclude` rules. Flag any skills found there and recommend moving them to `~/.gemini/config/skills/` if per-workspace filtering is desired.
4. **Paths**: Antigravity does not expand `~` inside `skills.json`. Use workspace-relative paths or absolute paths (`/home/...`).

## Domain Grouping Heuristics for Auditing

Group installed global skills from `~/.gemini/config/skills/` by domain, then exclude groups absent from the workspace profile:

| Domain Group | Typical Signals to Keep | Common Skills to Exclude When Absent |
| --- | --- | --- |
| **GCP / BigQuery / Airflow / Dataform** | `workflow_settings.yaml`, `dbt_project.yml`, `*.sqlx`, `google-cloud-*` deps, Airflow DAGs | `accidental-data-loss-prevention`, `bigquery-ai-ml`, `bigquery-bigframes`, `bigquery-data-transfer-service`, `bigquery-graph`, `bigquery-sql`, `building-data-apps`, `data-autocleaning`, `dataform-bigquery`, `dbt-bigquery`, `discovering-gcp-data-assets`, `enforcing-resource-attribution`, `federate-lakehouse-catalog`, `gcloud-auth-verification`, `gcp-composer-troubleshooting`, `gcp-data-pipelines`, `gcp-dataflow`, `gcp-managed-airflow-dag-authoring`, `gcp-managed-airflow-migrations`, `gcp-managed-airflow-recommendations`, `gcp-pipeline-orchestration`, `gcp-pipeline-resource-provisioning`, `gcp-spark`, `gcs-security-assessment`, `google-cloud-storage-basics` |
| **Scientific / ML / Academic** | `torch`, `transformers`, `sympy`, `networkx`, `*.ipynb`, `.m` files, manuscript `.tex` | `exploratory-data-analysis`, `matlab`, `ml-best-practices`, `networkx`, `notebook-guidance`, `scientific-visualization`, `scientific-writing`, `sympy`, `transformers` |
| **OS / Desktop / Omabuntu** | Only relevant when working directly on Linux/GNOME/Omabuntu config in `$HOME` | `omabuntu`, `system-diagnostics` |
| **Document / Media Parsing** | PDF/Office parsing pipelines, document ingestion | `liteparse`, `markitdown` |
| **Frontend / UI Design** | React, Vue, Svelte, Next.js, Tailwind, CSS/UI components | `unslop-ui` |
| **Meta / Skill Authoring** | Creating/repairing skills or diagnosing agent sessions | `diagnosing-superpowers`, `find-skills`, `skill-repair`, `writing-skills` |

*Note:* Only list skills actually present in `scan-workspace.sh`'s `GLOBAL SKILLS` output.

## Tension & Conflict Check

Check if competing workflow philosophies are active simultaneously:
- **`using-superpowers` + `ponytail*`**: `using-superpowers` mandates formal process gates (`brainstorming`, `writing-plans`, `subagent-driven-development`), while `ponytail*` pushes for minimal one-shot changes. If the workspace wants lightweight coding, exclude `using-superpowers` (and unused `superpowers` ceremony skills) or vice versa.
- **Keep core engineering hygiene active** unless replaced by hooks: `systematic-debugging`, `test-driven-development`, `verification-before-completion`, `requesting-code-review`, `receiving-code-review`, plus language-matched skills (e.g., `python-patterns`, `managing-python-dependencies` for Python repos).

## Verification

After writing `.agents/skills.json`:
- **CLI (`agy`)**: Run `/skills reload`, then `/skills` to confirm excluded skills are gone.
- **Antigravity App**: Open **Settings → Projects → [project] → Customizations** and inspect the active skills list and token budget.
