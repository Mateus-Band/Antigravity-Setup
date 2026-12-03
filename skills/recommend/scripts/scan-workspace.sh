#!/usr/bin/env bash
# Read-only workspace & Antigravity customization scanner for agy-setup.
set -euo pipefail

TARGET_INPUT="${1:-.}"
if [[ ! -d "$TARGET_INPUT" ]]; then
  echo "ERROR: Target directory does not exist: $TARGET_INPUT" >&2
  exit 1
fi

TARGET_DIR="$(cd "$TARGET_INPUT" && pwd -P)"
GIT_ROOT="$(git -C "$TARGET_DIR" rev-parse --show-toplevel 2>/dev/null || true)"

join_commas() {
  paste -sd ',' - | sed 's/,/, /g'
}

list_matches() {
  local label="$1"
  shift
  local found=()
  local pattern match
  shopt -s nullglob dotglob
  for pattern in "$@"; do
    for match in "$TARGET_DIR"/$pattern; do
      [[ -e "$match" ]] && found+=("${match#"$TARGET_DIR"/}")
    done
  done
  shopt -u nullglob dotglob
  if [[ ${#found[@]} -gt 0 ]]; then
    printf '%s: %s\n' "$label" "$(printf '%s\n' "${found[@]}" | sort -u | join_commas)"
  else
    printf '%s: (none)\n' "$label"
  fi
}

echo "=== WORKSPACE ==="
echo "Target path: $TARGET_DIR"
echo "Git root: ${GIT_ROOT:-"(not a git repository)"}"
echo "Top-level entries:"
ls -1A "$TARGET_DIR" 2>/dev/null | head -n 60 || true

echo ""
list_matches "Stack manifests" \
  "package.json" "pyproject.toml" "requirements*.txt" "Cargo.toml" "go.mod" \
  "pom.xml" "build.gradle*" "Dockerfile" "docker-compose*.yml" "compose*.yml" \
  "Makefile" "dbt_project.yml" "workflow_settings.yaml" "terraform" "*.tf"

list_matches "Linter/Formatter/Typecheck" \
  "ruff.toml" ".ruff.toml" "mypy.ini" "pyrightconfig.json" "tsconfig.json" \
  ".prettierrc*" "prettier.config.*" ".eslintrc*" "eslint.config.*" "biome.json"

list_matches "Test directories" "tests" "test" "__tests__"
list_matches "Sensitive / Lock files" \
  ".env" ".env.*" "credentials.json" "secrets.yaml" "secrets.yml" \
  "package-lock.json" "pnpm-lock.yaml" "yarn.lock" "uv.lock" "poetry.lock" "Cargo.lock"

echo ""
echo "=== MANIFEST EXCERPTS ==="
for mf in "package.json" "pyproject.toml"; do
  if [[ -f "$TARGET_DIR/$mf" ]]; then
    echo "--- $mf (first 60 lines) ---"
    head -n 60 "$TARGET_DIR/$mf"
  fi
done

echo ""
echo "=== EXISTING AGY CONFIG ==="
for doc in "AGENTS.md" "GEMINI.md"; do
  if [[ -f "$TARGET_DIR/$doc" ]]; then
    echo "$doc: present ($(wc -l < "$TARGET_DIR/$doc") lines)"
  else
    echo "$doc: missing"
  fi
done

if [[ -d "$TARGET_DIR/.agents" ]]; then
  echo ".agents/ contents:"
  for sub in skills agents rules; do
    if [[ -d "$TARGET_DIR/.agents/$sub" ]]; then
      items="$(ls -1A "$TARGET_DIR/.agents/$sub" 2>/dev/null | join_commas || true)"
      echo "  .agents/$sub/: ${items:-"(empty)"}"
    fi
  done
  for cfg in skills.json rules.json agents.json plugins.json hooks.json mcp_config.json; do
    if [[ -f "$TARGET_DIR/.agents/$cfg" ]]; then
      echo "  .agents/$cfg: present"
    fi
  done
  for print_cfg in skills.json hooks.json; do
    if [[ -f "$TARGET_DIR/.agents/$print_cfg" ]]; then
      echo "--- .agents/$print_cfg ---"
      cat "$TARGET_DIR/.agents/$print_cfg"
    fi
  done
else
  echo ".agents/: missing"
fi

echo ""
echo "=== GLOBAL SKILLS (~/.gemini/config/skills) ==="
GLOBAL_SKILLS_DIR="$HOME/.gemini/config/skills"
if [[ -d "$GLOBAL_SKILLS_DIR" ]]; then
  mapfile -t global_skills < <(find "$GLOBAL_SKILLS_DIR" -mindepth 1 -maxdepth 1 ! -name '.*' -printf '%f\n' | sort)
  echo "Total count: ${#global_skills[@]}"
  if [[ ${#global_skills[@]} -gt 0 ]]; then
    printf '%s\n' "${global_skills[@]}"
  fi
else
  echo "(directory not found: $GLOBAL_SKILLS_DIR)"
fi

echo ""
echo "=== HOME / CLI-ONLY SKILLS CHECK ==="
check_extra_skills_dir() {
  local dir="$1"
  local note="$2"
  if [[ -d "$dir" ]]; then
    mapfile -t items < <(find "$dir" -mindepth 1 -maxdepth 1 ! -name '.*' -printf '%f\n' | sort)
    if [[ ${#items[@]} -gt 0 ]]; then
      echo "$dir ($note) [${#items[@]}]:"
      printf '  %s\n' "${items[@]}"
    else
      echo "$dir: empty"
    fi
  else
    echo "$dir: not present"
  fi
}

check_extra_skills_dir "$HOME/.gemini/skills" "CLI-only; overrides and ignores manifest exclude"
check_extra_skills_dir "$HOME/.gemini/antigravity-cli/skills" "CLI-only; overrides and ignores manifest exclude"
check_extra_skills_dir "$HOME/.agents/skills" "workspace-scoped when CWD is \$HOME"

echo ""
echo "=== INSTALLED PLUGINS, GLOBAL HOOKS & MCP ==="
PLUGINS_DIR="$HOME/.gemini/config/plugins"
if [[ -d "$PLUGINS_DIR" ]]; then
  plugins_list="$(find "$PLUGINS_DIR" -mindepth 1 -maxdepth 1 ! -name '.*' -printf '%f\n' | sort | join_commas || true)"
  echo "Global plugins: ${plugins_list:-"(none)"}"
else
  echo "Global plugins: (none)"
fi

python3 - "$HOME/.gemini/config/hooks.json" "$HOME/.gemini/config/mcp_config.json" <<'PY'
import json
import os
import sys

hooks_path, mcp_path = sys.argv[1], sys.argv[2]

def read_keys(path, nested_key=None):
    if not os.path.isfile(path):
        return "(file not found)"
    try:
        with open(path, "r", encoding="utf-8") as fh:
            data = json.load(fh)
        obj = data.get(nested_key, {}) if nested_key else data
        if isinstance(obj, dict) and obj:
            return ", ".join(sorted(obj.keys()))
        return "(none)"
    except Exception as exc:
        return f"(parse error: {exc})"

print("Global hooks:", read_keys(hooks_path))
print("Global MCP servers:", read_keys(mcp_path, "mcpServers"))
PY
