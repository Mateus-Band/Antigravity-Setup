# Antigravity Workspace Setup (`agy-setup`)

Native Antigravity (`agy`) adaptation of Anthropic's `claude-code-setup` plugin, expanded with global skills hygiene via `.agents/skills.json` `exclude` manifests and Harness Engineering audits (`AGENTS.md` + deterministic `hooks.json`).

## What It Does

The `recommend` skill performs a **read-only** scan of the current workspace and your global `~/.gemini/config/` customization inventory, then recommends:

- **Skills Hygiene (`.agents/skills.json`)** — Exact `exclude` list tailored to the project domain so irrelevant global skills (e.g., GCP/BigQuery on local Python apps) and conflicting workflow skills do not clutter your context or 20,000-token customization budget.
- **Harness Map (`AGENTS.md`)** — Concise project entry point with exact test/lint commands and invariants when missing or incomplete.
- **Lifecycle Hooks (`.agents/hooks.json`)** — Top 1–2 high-value deterministic checks (`PostToolUse` format/lint/test, `PreToolUse` sensitive-file protection).
- **Workspace Skills (`.agents/skills/`)** — Top 1–2 repeatable project workflows with native Antigravity frontmatter and negative triggers.
- **Custom Subagents (`.agents/agents/*.md`)** — Top 1–2 isolated reviewers or test/doc generators using valid Antigravity tool names (`read_file`, `edit_file`, `write_file`, `run_command`, `send_message`).
- **MCP Servers & Plugins** — Top 1–2 integrations (`mcp_config.json` via Stdio or Streamable HTTP, and `agy plugin install`).

**Read-only guarantee:** Running `/agy-setup:recommend` inspects files and outputs recommendations + copy-paste-ready configs without creating or modifying workspace files unless you explicitly ask to apply them afterward.

## Installation

Install directly in Antigravity (`agy`) from GitHub:

```bash
agy plugin install https://github.com/Mateus-Band/Antigravity-Setup
```

## Usage

Inside Antigravity CLI (`agy`) or Antigravity App:

```text
/agy-setup:recommend
```

Or describe what you want in natural language:

- `"recommend automations for this project"`
- `"configure agy for this workspace"`
- `"generate .agents/skills.json exclude for this project"`
- `"what hooks should I add here?"`

## Managing the Plugin

```bash
agy plugin list
agy plugin disable agy-setup
agy plugin enable agy-setup
```

## Credits

Antigravity-native adaptation of Anthropic's [`claude-code-setup`](https://github.com/anthropics/claude-plugins-official/tree/main/plugins/claude-code-setup) plugin (Apache-2.0).

