#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_DIR"

case "${1:-}" in
  add) [ "$#" -eq 3 ] && args=(add "$2" --skill "$3" --project -a universal -y) ;;
  update) [ "$#" -eq 1 ] && args=(update --project -y) ;;
esac
if [ -z "${args[0]:-}" ]; then
  echo "Usage: $0 add <owner/repo> <skill> | update" >&2
  exit 1
fi

# The CLI replaces links with directories. Give it copies of the locked skills.
project="$(mktemp -d)"
trap 'rm -rf "$project"' EXIT
mkdir -p "$project/.agents/skills"
cp skills-lock.json "$project/"
locked_names="$(jq -r '.skills | keys[]' skills-lock.json)"
while IFS= read -r name; do
  [ -n "$name" ] || continue
  cp -R "skills/$name" "$project/.agents/skills/"
done <<< "$locked_names"

(cd "$project" && bun x skills "${args[@]}")

# Check all destinations before importing any changes.
names="$(jq -r '.skills | keys[]' "$project/skills-lock.json")"
while IFS= read -r name; do
  [ -n "$name" ] || continue
  source_dir="$project/.agents/skills/$name"
  if [[ ! "$name" =~ ^[a-zA-Z0-9_-]+$ ]] || [ -L "$source_dir" ] || [ ! -f "$source_dir/SKILL.md" ]; then
    echo "Invalid skill in temporary project: $name" >&2
    exit 1
  fi
  if [ -L "skills/$name" ] || ! git diff --quiet -- "skills/$name" ||
    [ -n "$(git ls-files --others -- "skills/$name")" ]; then
    echo "Refusing to overwrite local changes in skills/$name" >&2
    exit 1
  fi
  if ! jq -e --arg name "$name" '.skills | has($name)' skills-lock.json >/dev/null; then
    for path in "skills/$name" ".agents/skills/$name" ".claude/skills/$name"; do
      if [ -e "$path" ] || [ -L "$path" ]; then
        echo "Refusing to overwrite $path" >&2
        exit 1
      fi
    done
  fi
done <<< "$names"

mkdir "$project/previous"
while IFS= read -r name; do
  [ -n "$name" ] || continue
  source_dir="$project/.agents/skills/$name"
  if [ -d "skills/$name" ]; then
    diff -qr "skills/$name" "$source_dir" >/dev/null && continue
    mv "skills/$name" "$project/previous/"
    if ! mv "$source_dir" skills/; then
      mv "$project/previous/$name" skills/
      exit 1
    fi
  else
    mv "$source_dir" skills/
    ln -s "../../skills/$name" ".agents/skills/$name"
    ln -s "../../skills/$name" ".claude/skills/$name"
  fi
done <<< "$names"
cp "$project/skills-lock.json" skills-lock.json
