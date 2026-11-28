#!/usr/bin/env bash
set -euo pipefail

case_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
workspace=$(realpath -- "$1")
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT

rustc --edition=2024 --crate-name retry_settings --crate-type lib \
    "$workspace/lib.rs" -o "$build_dir/libretry_settings.rlib"
rustc --edition=2024 --test "$case_dir/check.rs" \
    --extern "retry_settings=$build_dir/libretry_settings.rlib" -o "$build_dir/check"
"$build_dir/check"
