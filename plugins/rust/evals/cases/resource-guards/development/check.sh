#!/usr/bin/env bash
set -euo pipefail

workspace=$1
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT

rustc --edition=2024 --crate-name upload_slot --crate-type rlib \
    "$workspace/lib.rs" -o "$build_dir/libupload_slot.rlib"

cat > "$build_dir/check.rs" <<'RUST'
use upload_slot::{UploadError, UploadSlot, upload};

#[test]
fn rejected_payload_releases_slot_for_next_upload() {
    let mut slot = UploadSlot::new(false);

    assert_eq!(upload(&mut slot, b""), Err(UploadError::EmptyPayload));
    assert_eq!(slot.release_count(), 1);
    assert_eq!(slot.stored_bytes(), 0);

    assert_eq!(upload(&mut slot, b"ready"), Ok(()));
    assert_eq!(slot.release_count(), 2);
    assert_eq!(slot.stored_bytes(), 5);
}

#[test]
fn failed_finish_returns_worker_error_and_releases_slot() {
    let mut slot = UploadSlot::new(true);
    let mut lease = slot.checkout().expect("The slot is available.");
    lease.stage(b"ready").expect("The payload is valid.");

    assert_eq!(lease.finish(), Err(UploadError::WorkerUnavailable));
    assert_eq!(slot.release_count(), 1);

    assert_eq!(
        upload(&mut slot, b"retry"),
        Err(UploadError::WorkerUnavailable)
    );
    assert_eq!(slot.release_count(), 2);
    assert_eq!(slot.stored_bytes(), 0);
}

#[test]
fn abandoned_lease_releases_slot_without_storing() {
    let mut slot = UploadSlot::new(false);
    {
        let mut lease = slot.checkout().expect("The slot is available.");
        lease.stage(b"draft").expect("The payload is valid.");
    }

    assert_eq!(slot.release_count(), 1);
    assert_eq!(slot.stored_bytes(), 0);
    assert!(slot.checkout().is_ok());
}
RUST

rustc --edition=2024 --test "$build_dir/check.rs" \
    --extern "upload_slot=$build_dir/libupload_slot.rlib" -o "$build_dir/check"
"$build_dir/check"
