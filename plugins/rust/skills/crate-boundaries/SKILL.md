---
name: crate-boundaries
description: Design or review Rust crate splits, dependency graphs, and shared public types.
---

# Rust crate boundaries

## Choose a boundary

If the change only affects code organization, use a module.
If callers need a smaller dependency graph, independent reuse, or a separate release, consider a crate. [Small crates](https://rust-unofficial.github.io/patterns/patterns/structural/small-crates.html)
Weigh the benefit against the cost of maintaining a new package and its public API.

Give a shared public type one definition in a crate that each consumer can depend on.
If callers need an existing public path, re-export the type at that path.

## Verify the boundary

Use `cargo tree -p PACKAGE -e normal` to check a consumer's normal dependency graph.
Match the target and feature flags to the consumer's build.
Use `cargo tree -d -p PACKAGE` to find multiple versions in the consumer's graph.
Trace a selected version with `cargo tree -i NAME@VERSION`. [Cargo tree](https://doc.rust-lang.org/cargo/commands/cargo-tree.html)

Rust gives types from distinct dependency versions distinct identities, even when their names and definitions match. [Cargo resolver](https://doc.rust-lang.org/cargo/reference/resolver.html#version-incompatibility-hazards)
Trace type definitions through public parameters, return types, trait bounds, and downcasts to the consumer.
If incompatible types must coexist, convert values at the boundary that exchanges them.

During development, build a downstream caller that uses the existing public paths and passes the shared type between crates.

## Review

Report only findings, with a location, effect on the consumer, and correction for each.
If a private duplicate causes a problem in scope, report that problem.
Keep sound private duplicates in your reasoning unless the user asks about them.
If the boundaries meet the requirements, report no findings.
