set positional-arguments

[no-cd]
default base="":
    bash scripts/ci/check.sh "$1"
