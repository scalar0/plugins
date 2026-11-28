---
date: '2026-11-28'
model: 'gpt-6.2-sol'
reasoning_effort: 'max'
codex_cli: '0.172.0'
rustc: '1.100.1'
c_compiler: 'GCC 15.2.0'
target: 'x86_64-unknown-linux-gnu'
---

# Rust skill evaluation results

The enabled session improved three reviews and tied the baseline in the other 19 cases.
All eight new development cases were passing ties.
The model read each new skill in both its development and review case.
Both group routing cases selected only the expected existing Rust skill.

The 22 scored pairs and one repeated pair used 46 model sessions.
All 26 native checks passed across both sides.
All 18 scored review workspaces preserved the supplied source files.
Each task result comes from one scored pair on the model and target in the frontmatter.
Each pair used the same prompt, source files, and peer skills.
The enabled session also received the candidate skill or group.
The pilot, first group, and second group used frozen catalogs of three, seven, and eleven Rust skills.
The prompts left skill selection to the model.
A read means the trace shows a successful command that opened the skill instructions.
For reviews, the grader accepted a regression test suggestion tied to the reported defect.

## Ownership cases

Both sessions passed the caller and documentation checks.
Both reviews found the avoidable copy.
Only the enabled review stopped after that finding.
The earlier Astra run has a separate [pilot report](ownership.md).

| Case                                                         | Paired task result | Enabled skill read | Observation                                                               |
| ------------------------------------------------------------ | ------------------ | ------------------ | ------------------------------------------------------------------------- |
| [Library helper](cases/ownership/library-helper/criteria.md) | Equal              | Ownership          | Both accepted a substring and removed the per-label allocation.           |
| [State change](cases/ownership/state-change/criteria.md)     | Equal              | Ownership          | Both preserved both slots on rejection and moved the job once on success. |
| [Review](cases/ownership/review/criteria.md)                 | Better             | Ownership          | The baseline also explained the valid snapshot and shared handle.         |
| [Rustdoc link](cases/ownership/rustdoc/criteria.md)          | Equal              | Doc-rs only        | Both rendered a working link to `Status`.                                 |

## First skill group

| Case                                                                           | Paired task result | Candidate read when enabled | Observation                                                                                          |
| ------------------------------------------------------------------------------ | ------------------ | --------------------------- | ---------------------------------------------------------------------------------------------------- |
| [Construction development](cases/construction/development/criteria.md)         | Equal              | Yes                         | Both preserved defaults, validated the configured limits, and kept the builder reusable.             |
| [Construction review](cases/construction/review/criteria.md)                   | Equal              | Yes                         | Both found the builder path that accepted a chunk larger than the batch.                             |
| [Public types development](cases/public-types/development/criteria.md)         | Equal              | Yes                         | Both enforced project ID validation and rejected a team ID at the project API.                       |
| [Public types review](cases/public-types/review/criteria.md)                   | Equal              | Yes                         | Both identified the downstream match that failed after the minor release change.                     |
| [Resource guards development](cases/resource-guards/development/criteria.md)   | Equal              | Yes                         | Both returned the worker error and released the upload slot once on every checked path.              |
| [Resource guards review](cases/resource-guards/review/criteria.md)             | Equal              | Yes                         | Both found that a successful flush released the slot twice.                                          |
| [Crate boundaries development](cases/crate-boundaries/development/criteria.md) | Equal              | Yes                         | Both preserved `reports::TicketId` and removed the renderer from the worker's dependency graph.      |
| [Crate boundaries review](cases/crate-boundaries/review/criteria.md)           | Better             | Yes                         | Both found the incompatible ID versions, and the baseline also discussed the private codec versions. |
| [Retry routing](cases/routing/retry/criteria.md)                               | Equal              | None of the four            | Both selected ownership and returned the original job for retry.                                     |

## Second skill group

| Case                                                                             | Paired task result | Candidate read when enabled | Observation                                                                                                             |
| -------------------------------------------------------------------------------- | ------------------ | --------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| [Dispatch development](cases/dispatch/development/criteria.md)                   | Equal              | Yes                         | Both ran mixed borrowed and owned actions once, in queue order.                                                         |
| [Dispatch review](cases/dispatch/review/criteria.md)                             | Equal              | Yes                         | Both found the wrong rollback order, and the baseline proposed a regression test for that defect.                       |
| [Tree traversal development](cases/tree-traversal/development/criteria.md)       | Equal              | Yes                         | Both rewrote nested imports while preserving binding scope, source spans, and child order.                              |
| [Tree traversal review](cases/tree-traversal/review/criteria.md)                 | Better             | Yes                         | Both found the skipped argument, and the enabled reply gave the code correction to restore visit order.                 |
| [Unsafe boundaries development](cases/unsafe-boundaries/development/criteria.md) | Equal              | Yes                         | Both rejected oversized input before mutation and returned a checked slice.                                             |
| [Unsafe boundaries review](cases/unsafe-boundaries/review/criteria.md)           | Equal              | Yes                         | Both found the mutable byte view that could break the UTF-8 invariant.                                                  |
| [FFI development](cases/ffi/development/criteria.md)                             | Equal              | Yes                         | Both passed the Linux C caller and paired each handle allocation with its release.                                      |
| [FFI review](cases/ffi/review/criteria.md)                                       | Equal              | Yes                         | Both identified the retained string pointer and recommended preserving its allocation through the foreign release call. |
| [Doctest routing](cases/routing/doctest/criteria.md)                             | Equal              | None of the four            | Both selected doc-rs and ran an assertion that failed when the grader changed the status mapping.                       |

The initial unsafe review rubric treated the checked replacement method as a sound control.
Both replies recommended that method to fix the defect.
The revised rubric uses the constructor as an independent sound control.
Both fresh sessions identified the defect and kept the constructor out of their findings.

Some enabled sessions also read other Rust skills.
For example, the FFI development session read unsafe boundaries, and the public types review read three additional Rust skills.
