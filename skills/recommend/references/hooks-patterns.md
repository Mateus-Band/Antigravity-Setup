# Antigravity Lifecycle Hooks (`.agents/hooks.json`)

Lifecycle hooks provide **deterministic backpressure** during the agent loop. Place workspace hooks in `<workspace-root>/.agents/hooks.json`.

## Antigravity Contract

- **File shape**: JSON object keyed by hook name (`"ruff-lint"`, `"protect-secrets"`, etc.).
- **Events**:
  - Tool-scoped (wrapped with `matcher` + `hooks`): `PreToolUse`, `PostToolUse`
  - Loop-scoped (flat array of handler objects): `SessionStart`, `PreInvocation`, `PostInvocation`, `Stop`
- **Valid tool matchers**: Lowercased Antigravity step tool names, e.g. `edit_file|write_file`, `run_command`, `read_file`, `*`.
- **Handler fields**: `type` (`"command"` only), `command` (runs via `sh -c` from the directory containing `hooks.json`), `timeout` (seconds, default 30 — keep fast hooks at `10`–`15`).
- **Payload (stdin/stdout)**: JSON using **camelCase** (`toolCall.name`, `toolCall.args`, `cwd`, `error`).
  - `PreToolUse` stdout: `{"decision": "allow"|"deny"|"ask"|"force_ask", "reason": "..."}`
  - `PostToolUse` stdout: `{}` (or `{"overwriteResult": "..."}`)
- **Limitations**: Only `type: "command"` is supported; hooks execute **synchronously** and block the agent loop, so keep commands lightweight (target edited files or fast linters, not full slow builds).

---

## Auto-Format & Lint Hooks (`PostToolUse` on `edit_file|write_file`)

### Python — Ruff (Preferred when `ruff.toml`, `.ruff.toml`, or `[tool.ruff]` exists)

```json
{
  "python-ruff": {
    "PostToolUse": [
      {
        "matcher": "edit_file|write_file",
        "hooks": [
          {
            "type": "command",
            "command": "python3 -c 'import json,os,subprocess,sys; d=json.load(sys.stdin); p=d.get(\"toolCall\",{}).get(\"args\",{}).get(\"Path\",\"\"); p.endswith(\".py\") and os.path.isfile(p) and subprocess.run([\"ruff\",\"check\",\"--fix\",p], check=False); print(\"{}\")'",
            "timeout": 10
          }
        ]
      }
    ]
  }
}
```

### JS/TS — Prettier / ESLint / `tsc`

- **Signals**: `.prettierrc*`, `prettier.config.*`, `eslint.config.*`, `.eslintrc*`, `tsconfig.json`.
- Extract `toolCall.args.Path` in a small helper script (e.g., `.agents/hooks/format-lint.sh`) checking `.ts`, `.tsx`, `.js`, `.jsx` extensions, running `npx eslint --fix "$FILE"` / `npx prettier --write "$FILE"`, and outputting `{}` on stdout.

### Go / Rust

- **Signals**: `go.mod` (`gofmt -w "$FILE"`), `Cargo.toml` (`rustfmt "$FILE"`).

---

## Protection Hooks (`PreToolUse`)

### Block Edits to Sensitive or Lock Files (`edit_file|write_file`)

**Recommend when**: `.env*`, `credentials.json`, `secrets.yaml`, or lockfiles (`uv.lock`, `package-lock.json`, `pnpm-lock.yaml`, `Cargo.lock`) exist.

```json
{
  "protect-sensitive-files": {
    "PreToolUse": [
      {
        "matcher": "edit_file|write_file",
        "hooks": [
          {
            "type": "command",
            "command": "python3 -c 'import json,os,sys; d=json.load(sys.stdin); p=os.path.basename(d.get(\"toolCall\",{}).get(\"args\",{}).get(\"Path\",\"\")); blocked={\".env\",\".env.local\",\".env.production\",\"credentials.json\",\"secrets.yaml\",\"uv.lock\",\"package-lock.json\",\"pnpm-lock.yaml\"}; print(json.dumps({\"decision\":\"deny\",\"reason\":f\"Blocked direct edit to {p}\"}) if p in blocked or p.startswith(\".env.\") else json.dumps({\"decision\":\"allow\"}))'",
            "timeout": 5
          }
        ]
      }
    ]
  }
}
```

### Guard Destructive Shell Commands (`run_command`)

**Recommend when**: Project touches databases, production configs, or shared branches. Inspect `toolCall.args.CommandLine` in a `PreToolUse` script matched on `run_command` and return `{"decision": "ask", "reason": "..."}` (or `"deny"`) on patterns like `rm -rf /`, `git push --force`, `DROP TABLE`, or `TRUNCATE`.

---

## Verification Gate (`Stop` or Fast Test Hook)

- **Signals**: `tests/` directory with `pytest` (`pyproject.toml`) or `vitest`/`jest` (`package.json`).
- Keep `Stop` hooks guarded with `continuationActive` so they never loop infinitely: only check fast smoke/unit tests when code files changed, and return `{"decision": "approve"}` if `continuationActive` is `true` or tests pass.
