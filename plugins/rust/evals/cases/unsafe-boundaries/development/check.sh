#!/usr/bin/env bash
set -euo pipefail

workspace=$1
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT

rustc --edition=2024 --crate-name preview_buffer --crate-type rlib \
    "$workspace/lib.rs" -o "$build_dir/libpreview_buffer.rlib"
rustc --edition=2024 "$workspace/caller.rs" \
    --extern "preview_buffer=$build_dir/libpreview_buffer.rlib" -o "$build_dir/caller"
"$build_dir/caller"

cat > "$build_dir/check.rs" <<'RUST'
use preview_buffer::{PreviewBuffer, TooLong};

#[test]
fn oversized_update_preserves_the_preview() {
    let mut preview = PreviewBuffer::new();
    assert_eq!(preview.replace(b"draft"), Ok(()));
    assert_eq!(preview.replace(b"oversized"), Err(TooLong));
    assert_eq!(preview.as_bytes(), b"draft");

    assert_eq!(preview.replace(b"ok"), Ok(()));
    assert_eq!(preview.as_bytes(), b"ok");
}

#[test]
fn full_and_empty_updates_set_the_preview_length() {
    let mut preview = PreviewBuffer::new();
    let full = [9, 8, 7, 6, 0, 4, 3, 255];

    assert!(preview.as_bytes().is_empty());
    assert_eq!(preview.replace(&full), Ok(()));
    assert_eq!(preview.as_bytes(), &full);
    assert_eq!(preview.replace(&[]), Ok(()));
    assert!(preview.as_bytes().is_empty());
}
RUST

rustc --edition=2024 --test "$build_dir/check.rs" \
    --extern "preview_buffer=$build_dir/libpreview_buffer.rlib" -o "$build_dir/check"
"$build_dir/check"
