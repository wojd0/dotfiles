#!/usr/bin/env bash
set -euo pipefail

SETTINGS_FILE="$HOME/.claude/settings.json"
MANAGED_FILE="$(dirname "$0")/claude-settings.json"

if ! command -v jq >/dev/null 2>&1; then
  echo "error: jq is required; run ./scripts/install.sh first" >&2
  exit 1
fi

mkdir -p "$(dirname "$SETTINGS_FILE")"

if [ ! -s "$SETTINGS_FILE" ]; then
  echo '{}' > "$SETTINGS_FILE"
fi

tmp_file="$(mktemp)"
trap 'rm -f "$tmp_file"' EXIT

jq --slurpfile managed "$MANAGED_FILE" '. * $managed[0]' "$SETTINGS_FILE" > "$tmp_file"
cat "$tmp_file" > "$SETTINGS_FILE"
echo "updated env, history retention, and MCP settings in $SETTINGS_FILE"
