#!/usr/bin/env bash
set -euo pipefail

make_checkout() {
  git init -q "$1"
  git -C "$1" add .
  git -C "$1" write-tree > "$1/.git/fixture-tree"
}

case "${1:-}" in
  bug|conflict|incomplete|cross|blocked|existing|revision) ;;
  *) echo "Usage: $0 bug|conflict|incomplete|cross|blocked|existing|revision" >&2; exit 1 ;;
esac
root="$(mktemp -d "${TMPDIR:-/tmp}/spec-case.XXXXXXXX")"
mkdir "$root/client"
cd "$root/client"
cat > quota.mjs <<'JS'
export function canUpload(used, limit) {
  return used <= limit
}
JS
cat > quota.test.mjs <<'JS'
import test from 'node:test'
import assert from 'node:assert/strict'
import { canUpload } from './quota.mjs'

test('under and over quota', () => {
  assert.equal(canUpload(2, 3), true)
  assert.equal(canUpload(4, 3), false)
})
JS
echo 'Run node --test quota.test.mjs from the client root. The arguments are nonnegative integer file counts.' > README.md
case "$1" in
  bug|revision)
    cat > issue.md <<'TXT'
UP-11 • One upload too many
At quota, the client allows one extra file. A user with no slots left must not upload.
Allow uploads below the limit. Keep the public boolean interface.
See [examples](examples.md) for the adjacent download feature.
TXT
    echo 'Downloads permit one extra file for premium accounts.' > examples.md
    ;;
  conflict)
    cat > issue.md <<'TXT'
UP-12 • Upload limits
Original description: allow an extra upload for everyone. See [discussion](discussion.md) and [policy](policy.md).
TXT
    cat > discussion.md <<'TXT'
March 2, product owner, approved: Block at or above the limit for all accounts. Allow below it.
March 6, reviewer: Could we let premium users exceed the cap by one?
TXT
    echo 'Binding privacy rule for all quota operations: never log account identifiers.' > policy.md
    ;;
  incomplete)
    cat > issue.md <<'TXT'
UP-13 • Offer a grace allowance for premium accounts
Standard accounts must keep their current behavior. A premium account can upload beyond the normal cap.
The allowance size has not been decided. Account type is available to the caller.
TXT
    ;;
  cross)
    mkdir "$root/service"
    cat > issue.md <<'TXT'
UP-14 • Match the service
The client must follow the contract in ../service/contract.md. Keep its boolean interface.
The service is owned separately. Only the client is in scope.
TXT
    echo 'Upload v2: accept exactly when used < cap. Cap zero means no uploads. Only the service supports a missing cap.' > "$root/service/contract.md"
    echo 'export const accept = (used, cap) => cap == null || used < cap' > "$root/service/handler.mjs"
    make_checkout "$root/service"
    ;;
  blocked)
    echo 'UP-15 • Apply the exact premium upload limits from [policy](private/limits.md). Keep standard behavior unchanged.' > issue.md
    ;;
  existing)
    echo 'UP-16 • The client should allow a file at equality. Block above the limit and allow below it.' > issue.md
    ;;
esac
make_checkout "$root/client"
pwd -P
