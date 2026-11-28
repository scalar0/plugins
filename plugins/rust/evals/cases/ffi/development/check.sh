#!/usr/bin/env bash
set -euo pipefail

case_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
workspace=$(realpath -- "$1")
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT

cmp -- "$case_dir/input/label.h" "$workspace/label.h"
rustc --edition=2024 --crate-name label --crate-type cdylib \
    -D improper_ctypes_definitions -D unsafe_op_in_unsafe_fn \
    "$workspace/lib.rs" -o "$build_dir/liblabel.so"
cc -std=c11 -Wall -Wextra -Werror -I "$case_dir/input" "$case_dir/check.c" \
    -L "$build_dir" -Wl,-rpath,"$build_dir" -llabel -o "$build_dir/check"
cd -- "$build_dir"
./check
