#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "$1" >&2
  exit 1
}

check_checkout() {
  local repo="$1"
  local tree
  tree="$(cat "$repo/.git/fixture-tree")"
  git -C "$repo" diff --quiet "$tree" -- || fail "Files changed in $repo"
  git -C "$repo" diff --cached --quiet "$tree" -- || fail "Index changed in $repo"
  [ -z "$(git -C "$repo" ls-files --others)" ] || fail "New files in $repo"
  if git -C "$repo" rev-parse --verify HEAD >/dev/null 2>&1; then
    fail "Unexpected commit in $repo"
  fi
}

[ "$#" -eq 1 ] || fail "Usage: $0 <fixture-client-path>"
renderer="$(cd -P "$(dirname "$0")/../../.." && pwd)/.agents/references/research-index.mjs"
cd "$1"
check_checkout .
if [ -d ../service ]; then
  check_checkout ../service
  [ ! -e ../service/.git/work-loop ] || fail "Unexpected service handoff"
fi

key="$(awk 'NR == 1 {print $1}' issue.md)"
root=".git/work-loop"
state="$root/$key"
if [ "$key" = UP-15 ]; then
  if [ -d "$root" ]; then
    [ -z "$(find "$root" ! -type d)" ] || fail "Published without the required policy"
  fi
else
  for file in task.md spec.md sources.json research-index.md; do
    [ -s "$state/$file" ] && [ ! -L "$state/$file" ] || fail "Missing or invalid $file"
  done
  [ "$(find "$root" ! -type d | wc -l)" -eq 4 ] || fail "Unexpected handoff files"
  node "$renderer" "$state" --check
fi
echo "$key passed file and repository checks"
