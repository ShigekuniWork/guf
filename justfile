# Build, test, and inspect Bazel targets.
mod bazel 'justfiles/bazel.just'
# Manage the shared local Grafana and OpenTelemetry stack.
mod lgtm 'justfiles/lgtm.just'
# Format and lint Rust targets.
mod rust 'justfiles/rust.just'
# CI.
mod ci 'justfiles/ci.just'

default:
    @just --list
