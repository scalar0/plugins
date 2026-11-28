#!/usr/bin/env bash
set -euo pipefail

workspace=$(realpath -- "$1")
build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT

rustc --edition=2024 --crate-name label_queue --crate-type rlib \
    "$workspace/lib.rs" -o "$build_dir/liblabel_queue.rlib"

cat > "$build_dir/check.rs" <<'RUST'
use std::cell::Cell;

use label_queue::LabelQueue;

fn write_header(labels: &mut Vec<String>) {
    labels.push(String::from("header"));
}

#[test]
fn flush_runs_mixed_actions_in_order() {
    let section = String::from("shipping");
    let calls = Cell::new(0);
    let mut queue = LabelQueue::new();
    let mut labels = vec![String::from("existing")];

    queue.enqueue(write_header);
    queue.enqueue(|labels: &mut Vec<String>| {
        calls.set(calls.get() + 1);
        labels.push(format!("section {section}"));
    });
    {
        let footer = String::from("footer");
        queue.enqueue(move |labels: &mut Vec<String>| labels.push(footer));
    }

    assert_eq!(calls.get(), 0);
    queue.flush(&mut labels);
    assert_eq!(labels, ["existing", "header", "section shipping", "footer"]);
    assert_eq!(calls.get(), 1);
}

#[test]
fn later_flush_runs_only_new_actions() {
    let mut queue = LabelQueue::default();
    let mut labels = Vec::new();
    queue.enqueue(write_header);
    queue.flush(&mut labels);
    queue.flush(&mut labels);

    let next = String::from("next");
    queue.enqueue(move |labels: &mut Vec<String>| labels.push(next));
    queue.flush(&mut labels);
    queue.flush(&mut labels);

    assert_eq!(labels, ["header", "next"]);
}
RUST

rustc --edition=2024 --test "$build_dir/check.rs" \
    --extern "label_queue=$build_dir/liblabel_queue.rlib" -o "$build_dir/check"
"$build_dir/check"
