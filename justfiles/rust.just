set positional-arguments

default:
    @just --list rust

# Format Rust sources in place.
[no-cd]
fmt *targets='//...':
    bazel run @rules_rust//:rustfmt -- "$@"

# Check Rust formatting.
[no-cd]
fmt-check *targets='//...':
    bazel build --config=rustfmt "$@"

# Run Clippy on Rust targets.
[no-cd]
clippy *targets='//...':
    bazel build --config=clippy "$@"
