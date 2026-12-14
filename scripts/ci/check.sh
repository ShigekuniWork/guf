#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/../.."

base="${1:-}"
targets=("//...")

# Use the pnpm version managed by Bazel.
bazel run --config=ci @pnpm -- \
    --dir "$PWD" install \
    --lockfile-only \
    --frozen-lockfile \
    --ignore-scripts

if [[ -n "$base" ]]; then
    if impacted="$(bash scripts/ci/impacted-targets.sh "$base")"; then
        if [[ -z "$impacted" ]]; then
            echo "No impacted Bazel rule targets."
            exit 0
        fi

        mapfile -t targets <<< "$impacted"
    else
        echo "Bazel Diff failed; checking all targets." >&2
    fi
fi

printf 'Selected target: %s\n' "${targets[@]}"

bazel build \
    --config=ci \
    --config=rustfmt \
    "${targets[@]}"

bazel build \
    --config=ci \
    --config=clippy \
    "${targets[@]}"

bazel test \
    --config=ci \
    --nobuild_tests_only \
    "${targets[@]}" || {
        status=$?
        if [[ "$status" -ne 4 ]]; then
            exit "$status"
        fi
    }
