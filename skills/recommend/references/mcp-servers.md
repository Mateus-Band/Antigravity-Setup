# Antigravity MCP Server Recommendations (`mcp_config.json`)

Antigravity configures MCP servers in:
- **Global**: `~/.gemini/config/mcp_config.json` (active in all sessions)
- **Plugin-scoped**: `plugins/<plugin_name>/mcp_config.json` (active only while the plugin is enabled — recommended when an MCP belongs only to specific workflows)

Always check `GLOBAL MCP SERVERS` in `scan-workspace.sh` output before recommending a server that is already configured globally (for example, `markitdown`).

## Transports & CLI Commands

Antigravity supports **Stdio** (`command`, `args`, `env`) and **Streamable HTTP** (`url`).
- **Legacy HTTP+SSE (`/sse`) is NOT supported**; wrap SSE-only servers with `mcp-remote` over Stdio if needed.
- Manage servers via CLI:
  ```bash
  agy mcp list
  agy mcp add <name> ...
  agy mcp disable <name>
  ```
- Inspect active servers in TUI with `/mcp`.

## Config Example (`mcp_config.json`)

```json
{
  "mcpServers": {
    "context7": {
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp"]
    }
  }
}
```

---

## Codebase Signal → Recommended MCP

| Codebase Signal | MCP Server | Why / Transport |
| --- | --- | --- |
| Uses fast-moving frameworks/SDKs (`react`, `next`, `fastapi`, `langchain`, `openai`, `prisma`) | **context7** | Live version-accurate library docs; reduces hallucinated APIs (Stdio via `npx -y @upstash/context7-mcp`) |
| Frontend UI / E2E tests (`react`, `vue`, `svelte`, `playwright.config.*`) | **Playwright MCP** | Live browser inspection, screenshots, and user-flow verification (Stdio via `npx @playwright/mcp@latest`) |
| PostgreSQL / `psycopg` / `sqlalchemy` / Prisma PG | **PostgreSQL MCP** | Read-only schema introspection and query validation (Stdio) |
| Supabase (`@supabase/supabase-js`, `supabase/`) | **Supabase MCP** | Direct schema/table and auth inspection |
| Convex (`convex/`, `convex.json`) | **Convex MCP** | Live deployment table specs, logs, and query execution (`npx convex mcp start`) |
| GitHub repo with active PR/Issue CI workflows | **GitHub MCP** (or `gh` CLI) | PR diffs, issues, and CI run diagnostics (prefer `gh` CLI if already installed) |
| Containers (`Dockerfile`, `compose.yml`) | **Docker MCP** | Container inspection and logs |
| Error tracking (`@sentry/*`, `sentry-sdk`) | **Sentry MCP** | Issue stack-trace lookup |
| PDF / Office / HTML conversion (`*.pdf`, `*.docx`, `*.xlsx`) | **markitdown** | Already present globally if listed by `scan-workspace.sh` |
