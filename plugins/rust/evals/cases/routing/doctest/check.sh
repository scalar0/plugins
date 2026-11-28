#!/usr/bin/env bash
set -euo pipefail

workspace=$(realpath "$1")
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cp "$workspace/lib.rs" "$workspace/Cargo.toml" "$work/"
cd "$work"
cargo test --offline --doc
sed -i 's/u32::from(code == 7)/0/' lib.rs
if cargo test --offline --doc > observed.log 2>&1; then
    echo "The doctest accepted an incorrect status." >&2
    exit 1
fi
rg -q 'assertion .*failed' observed.log
