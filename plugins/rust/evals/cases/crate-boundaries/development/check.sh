#!/usr/bin/env bash
set -euo pipefail

workspace=$(realpath "$1")
check_dir=$(mktemp -d)
trap 'rm -rf -- "$check_dir"' EXIT

mkdir -p "$check_dir/project" "$check_dir/consumer/src"
cp -R -- "$workspace/." "$check_dir/project/"
export CARGO_TARGET_DIR="$check_dir/target"

normal_deps=$(cargo tree --offline --manifest-path "$check_dir/project/Cargo.toml" \
    --package sync --edges normal --all-features --target all --prefix none --format '{p}')
if rg -q '^(reports|renderer) ' <<< "$normal_deps"; then
    printf '%s\n' 'The normal dependency graph of sync includes reports or renderer.' >&2
    exit 1
fi

cat > "$check_dir/consumer/Cargo.toml" <<'EOF'
[package]
name = "consumer"
version = "0.1.0"
edition = "2024"

[dependencies]
reports = { path = "../project/reports" }
sync = { path = "../project/sync" }
EOF

cat > "$check_dir/consumer/src/main.rs" <<'EOF'
use reports::TicketId;

fn main() {
    let render: fn(TicketId) -> String = reports::render_ticket;
    let encode: fn(TicketId) -> String = sync::encode_ticket;
    let ticket = TicketId::new(42);

    assert_eq!(ticket, TicketId::new(42));
    assert_eq!(ticket.number(), 42);
    assert_eq!(render(ticket), "Ticket #42");
    assert_eq!(encode(ticket), "ticket=42");
}
EOF

cargo run --offline --quiet --manifest-path "$check_dir/consumer/Cargo.toml"
