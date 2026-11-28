#!/usr/bin/env bash
set -euo pipefail

workspace=$(realpath "$1")
docs=$(mktemp -d)
trap 'rm -rf -- "$docs"' EXIT
rustdoc --edition=2024 --crate-name worker "$workspace/lib.rs" -o "$docs"
rg -q '<div class="docblock"><p>[^<]*<a [^>]*href="[^"]*struct\.Status\.html"' "$docs/worker/fn.status.html"
