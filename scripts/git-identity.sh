#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOCAL_DIR="$REPO_DIR/userconfig/local"
IDENTITIES_FILE="$LOCAL_DIR/.gitconfig.identities"
IDENTITIES_EXAMPLE="$LOCAL_DIR/.gitconfig.identities.example"
SECTION_PATTERN='^includeif\..*\.path$'

usage() {
  cat <<'EOF'
Usage:
  git-identity.sh add <name> <email> --match <remote-prefix> [--match <remote-prefix> ...] [--user-name <name>] [--signing-key <key>]
  git-identity.sh remove <name>
  git-identity.sh list
  git-identity.sh check [directory]

A remote prefix is host/path, for example github.com/HylandSoftware or gitlab.com/acme/team.
A repository whose remote URL starts with the prefix, over HTTPS or SSH, commits with the identity.
The default identity in ~/.gitconfig.local applies to all other repositories.
EOF
}

fail() {
  echo "error: $1" >&2
  exit 1
}

ensure_identities_file() {
  if [ ! -f "$IDENTITIES_FILE" ]; then
    cp "$IDENTITIES_EXAMPLE" "$IDENTITIES_FILE"
  fi
}

link_local_package() {
  (cd "$REPO_DIR" && stow --ignore='\.example$' --ignore='^\.secrets$' -d userconfig -t "$HOME" local)
}

validate_name() {
  case "$1" in
    ''|*[!a-z0-9-]*) fail "the identity name must use only lowercase letters, digits, and hyphens" ;;
  esac
}

identity_path_value() {
  printf '~/.gitconfig.identity.%s' "$1"
}

drop_identity_sections() {
  name="$1"
  expected="$(identity_path_value "$name")"
  ensure_identities_file
  kept="$(
    { git config --file "$IDENTITIES_FILE" --get-regexp "$SECTION_PATTERN" || true; } |
      while IFS= read -r line; do
        value="${line#* }"
        if [ "$value" != "$expected" ]; then
          printf '%s\n' "$line"
        fi
      done
  )"
  cp "$IDENTITIES_EXAMPLE" "$IDENTITIES_FILE"
  [ -n "$kept" ] || return 0
  while IFS= read -r line; do
    key="${line%% *}"
    value="${line#* }"
    url="${key#includeif.}"
    url="${url%.path}"
    git config --file "$IDENTITIES_FILE" "includeIf.${url}.path" "$value"
  done <<<"$kept"
}

add_match() {
  name="$1"
  prefix="$2"
  host="${prefix%%/*}"
  path="${prefix#*/}"
  [ "$host" != "$prefix" ] || fail "the remote prefix must look like host/path: $prefix"
  for url in "https://$host/$path/" "git@$host:$path/" "ssh://git@$host/$path/"; do
    git config --file "$IDENTITIES_FILE" "includeIf.hasconfig:remote.*.url:${url}**.path" "$(identity_path_value "$name")"
  done
}

cmd_add() {
  [ "$#" -ge 2 ] || { usage >&2; exit 1; }
  name="$1"
  email="$2"
  shift 2
  validate_name "$name"
  case "$email" in *@*.*) ;; *) fail "a valid email is required" ;; esac

  matches=()
  user_name=""
  signing_key=""
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --match) [ "$#" -ge 2 ] || fail "--match needs a value"; matches+=("$2"); shift 2 ;;
      --user-name) [ "$#" -ge 2 ] || fail "--user-name needs a value"; user_name="$2"; shift 2 ;;
      --signing-key) [ "$#" -ge 2 ] || fail "--signing-key needs a value"; signing_key="$2"; shift 2 ;;
      *) fail "unknown option: $1" ;;
    esac
  done
  [ "${#matches[@]}" -gt 0 ] || fail "at least one --match is required"

  identity_file="$LOCAL_DIR/.gitconfig.identity.$name"
  : >"$identity_file"
  git config --file "$identity_file" user.email "$email"
  if [ -n "$user_name" ]; then
    git config --file "$identity_file" user.name "$user_name"
  fi
  if [ -n "$signing_key" ]; then
    git config --file "$identity_file" user.signingkey "$signing_key"
  fi
  chmod 600 "$identity_file"

  drop_identity_sections "$name"
  for prefix in "${matches[@]}"; do
    add_match "$name" "$prefix"
  done

  link_local_package
  echo "Identity $name: $email for ${matches[*]}"
}

cmd_remove() {
  [ "$#" -eq 1 ] || { usage >&2; exit 1; }
  name="$1"
  validate_name "$name"
  drop_identity_sections "$name"
  rm -f "$HOME/.gitconfig.identity.$name" "$LOCAL_DIR/.gitconfig.identity.$name"
  echo "Removed identity $name"
}

cmd_list() {
  ensure_identities_file
  { git config --file "$IDENTITIES_FILE" --get-regexp "$SECTION_PATTERN" || true; } |
    while IFS= read -r line; do
      key="${line%% *}"
      value="${line#* }"
      name="${value#'~/.gitconfig.identity.'}"
      url="${key#includeif.hasconfig:remote.*.url:}"
      url="${url%.path}"
      email="$(git config --file "$LOCAL_DIR/.gitconfig.identity.$name" --get user.email 2>/dev/null || echo '?')"
      printf '%s\t%s\t%s\n' "$name" "$email" "$url"
    done
}

cmd_check() {
  root="${1:-$HOME/d}"
  [ -d "$root" ] || fail "no such directory: $root"
  status=0
  while IFS= read -r git_entry; do
    repo="$(dirname "$git_entry")"
    remote="$(git -C "$repo" remote get-url origin 2>/dev/null || echo '-')"
    email="$(git -C "$repo" config --get user.email 2>/dev/null || echo '-')"
    origin="$(git -C "$repo" config --show-origin --get user.email 2>/dev/null | awk '{print $1}' || true)"
    note=""
    if git -C "$repo" config --local --get user.email >/dev/null 2>&1; then
      note="  <-- repository-level user.email overrides the identity"
      status=1
    fi
    printf '%s\t%s\t%s\t%s%s\n' "$repo" "$remote" "$email" "${origin#file:}" "$note"
  done < <(find "$root" -maxdepth 3 -name .git -not -path '*/node_modules/*' 2>/dev/null | sort)
  return "$status"
}

command_name="${1:-}"
if [ "$#" -gt 0 ]; then
  shift
fi
case "$command_name" in
  add) cmd_add "$@" ;;
  remove) cmd_remove "$@" ;;
  list) cmd_list ;;
  check) cmd_check "$@" ;;
  *) usage; [ -z "$command_name" ] || exit 1 ;;
esac
