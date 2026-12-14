set positional-arguments

default:
    @just --list bazel

# Build the specified targets.
[no-cd]
build +args:
    bazel build "$@"

# Run tests for the specified targets.
[no-cd]
test +args:
    bazel test "$@"

# Run a Bazel target. Pass program arguments after --.
[no-cd]
run +args:
    bazel run "$@"

# Evaluate a Bazel query expression.
[no-cd]
query +args:
    bazel query "$@"

# Run a bazel-diff subcommand.
[no-cd]
diff +args:
    bazel-diff "$@"

# Run the workspace's pnpm through Bazel.
[no-cd]
pnpm +args:
    bazel run @pnpm -- --dir "$PWD" "$@"
