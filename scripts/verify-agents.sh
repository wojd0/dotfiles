#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO_DIR"

SKILL_LINK_DIRS=(.agents/skills .claude/skills)

fail() {
  echo "$1"
  exit 1
}

is_tracked() {
  git ls-files --error-unmatch -- "$1" >/dev/null 2>&1
}

if [ ! -d ".agents" ] || [ -L ".agents" ]; then
  fail ".agents must be a real directory at the repository root"
fi

if [ ! -d ".agents/rules" ]; then
  fail ".agents/rules must be a directory"
fi

if [ ! -f "skills-lock.json" ]; then
  fail "skills-lock.json is missing"
fi

locked_names="$(jq -r '.skills | keys[]' skills-lock.json)"
while IFS= read -r name; do
  [ -n "$name" ] || continue
  [ -f "skills/$name/SKILL.md" ] || fail "missing locked skill skills/$name/SKILL.md"
done <<< "$locked_names"

for skill_dir in skills/*; do
  if [ -L "$skill_dir" ] || [ ! -f "$skill_dir/SKILL.md" ]; then
    fail "$skill_dir must be a real directory containing SKILL.md"
  fi
  is_tracked "$skill_dir/SKILL.md" || fail "$skill_dir/SKILL.md must be tracked"

  for link_dir in "${SKILL_LINK_DIRS[@]}"; do
    link_path="$link_dir/${skill_dir##*/}"
    if [ ! -L "$link_path" ] || [ "$(readlink "$link_path")" != "../../$skill_dir" ]; then
      fail "$link_path must link to ../../$skill_dir"
    fi
    is_tracked "$link_path" || fail "$link_path must be tracked"
  done
done

for link_dir in "${SKILL_LINK_DIRS[@]}"; do
  for link_path in "$link_dir"/*; do
    if [ ! -d "skills/${link_path##*/}" ] && ! git check-ignore -q -- "$link_path"; then
      fail "$link_path has no source in skills/"
    fi
  done
done

is_user_only_skill() {
  awk '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    /^disable-model-invocation:[[:space:]]*true[[:space:]]*$/ { found = 1; exit }
    END { exit !found }
  ' "$1"
}

skill_files=()
while IFS= read -r skill_file; do
  if [[ "$skill_file" != skills/*/evals/* ]] && [ -f "$skill_file" ] && [ ! -L "$skill_file" ]; then
    skill_files+=("$skill_file")
  fi
done < <(git ls-files -- skills)

user_only_references=""
for skill_file in "${skill_files[@]}"; do
  skill_dir="${skill_file%/SKILL.md}"
  skill_name="${skill_dir##*/}"
  if [ "$skill_file" != "skills/$skill_name/SKILL.md" ] || ! is_user_only_skill "$skill_file"; then
    continue
  fi

  name_end='([^[:alnum:]_-]|$)'
  reference_pattern="\`[/\$]?$skill_name\`"
  reference_pattern+="|(^|[^[:alnum:]_./~-])[/\$]$skill_name([^[:alnum:]_/-]|$)"
  reference_pattern+="|skills/$skill_name$name_end"
  reference_pattern+="|(^|[^[:alnum:]_-])$skill_name[*\"']* skill$name_end"

  other_files=()
  for other_file in "${skill_files[@]}"; do
    case "$other_file" in
      "$skill_dir"/*) ;;
      *) other_files+=("$other_file") ;;
    esac
  done

  grep_status=0
  matches="$(grep -nHIE -- "$reference_pattern" "${other_files[@]}")" || grep_status=$?
  if [ "$grep_status" -gt 1 ]; then
    fail "could not search for references to the skill '$skill_name'"
  fi

  if [ -n "$matches" ]; then
    user_only_references+="user-invoked skill '$skill_name' is referenced by another skill:"$'\n'"$matches"$'\n'
  fi
done

if [ -n "$user_only_references" ]; then
  fail "$user_only_references"
fi

for agent_file in .agents/agents/*.md; do
  if [ ! -f "$agent_file" ]; then
    continue
  fi

  agent_name="$(basename "$agent_file" .md)"
  codex_file=".agents/agents/$agent_name.toml"

  if ! grep -qx "name: $agent_name" "$agent_file"; then
    echo "$agent_file must declare name: $agent_name"
    exit 1
  fi

  if [ ! -f "$codex_file" ] || ! grep -qx "name = \"$agent_name\"" "$codex_file"; then
    echo "$codex_file must declare name = \"$agent_name\""
    exit 1
  fi
done

provider_directories=(
  "agents"
  "claude"
  "codex"
  "cursor"
  "userskills"
)

for path in "${provider_directories[@]}"; do
  if [ -e "$path" ]; then
    fail "provider-specific and wrapper agent directories are not allowed; found $path"
  fi
done

echo "agent configuration uses root .agents, skills, and skills-lock.json"
