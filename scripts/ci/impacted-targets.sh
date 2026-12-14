#!/usr/bin/env bash
set -euo pipefail

base="${1:?Base revision is required}"
root="$PWD"
tmp="$(mktemp -d)"
workspace="$tmp/base"

cleanup() {
    git worktree remove --force "$workspace" >/dev/null 2>&1 || true
    rm -rf "$tmp"
}

trap cleanup EXIT

full() {
    printf '%s\n' '//...'
    exit 0
}

git cat-file -e "${base}^{commit}" || full

# Changes outside ordinary source files require full validation.
git diff --name-only -z "$base" HEAD > "$tmp/changed"

while IFS= read -r -d '' path; do
    case "$path" in
        apps/*.rs|apps/*.go|apps/*.js|apps/*.ts|\
        apps/*.svelte|apps/*.html|apps/*.css|\
        library/*.rs|library/*.go|library/*.js|library/*.ts)
            ;;
        *)
            full
            ;;
    esac
done < "$tmp/changed"

git worktree add --detach "$workspace" "$base" >&2

bazel-diff generate-hashes \
    -w "$workspace" \
    -b "$(command -v bazel)" \
    --bazelCommandOptions=--config=ci \
    "$tmp/base.json" >&2

bazel-diff generate-hashes \
    -w "$root" \
    -b "$(command -v bazel)" \
    --bazelCommandOptions=--config=ci \
    "$tmp/head.json" >&2

bazel-diff get-impacted-targets \
    --startingHashes "$tmp/base.json" \
    --finalHashes "$tmp/head.json" \
    -o "$tmp/impacted"

# Keep only existing rule targets in the current workspace.
bazel query --config=ci \
    'kind("rule", //...)' \
    --output=label > "$tmp/rules"

export LC_ALL=C

sed -E 's/^@@?\/\//\/\//' "$tmp/impacted" |
    sort -u > "$tmp/impacted.sorted"

sort -u "$tmp/rules" > "$tmp/rules.sorted"

comm -12 \
    "$tmp/impacted.sorted" \
    "$tmp/rules.sorted"
