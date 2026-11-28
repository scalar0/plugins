#!/usr/bin/env bash
set -euo pipefail

case_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
workspace=$1
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT

rustc --edition=2024 --crate-name imports --crate-type lib \
    "$workspace/lib.rs" -o "$build_dir/libimports.rlib"
rustc --edition=2024 --test "$case_dir/check.rs" \
    --extern "imports=$build_dir/libimports.rlib" -o "$build_dir/check"
"$build_dir/check"
