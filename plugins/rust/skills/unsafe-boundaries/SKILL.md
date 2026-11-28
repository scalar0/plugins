---
name: unsafe-boundaries
description: Develop and review Rust interfaces that contain unsafe operations and protect the invariants on which they depend.
---

# Rust unsafe boundaries

Use a safe type or operation when it meets the caller contract.

## Safety boundary

Identify the safety conditions for each unsafe operation. [The `unsafe` keyword](https://doc.rust-lang.org/reference/unsafe-keyword.html)
Keep the operations and the state they trust in the smallest module that can protect their invariants. [Modules around unsafe code](https://rust-unofficial.github.io/patterns/patterns/structural/unsafe-mods.html)
Keep that state private within the module.

Trace each way safe code can affect the invariant. [Working with unsafe](https://doc.rust-lang.org/nomicon/working-with-unsafe.html)

| Path         | Check                                                                                                |
| ------------ | ---------------------------------------------------------------------------------------------------- |
| Construction | Check each constructor, `Clone`, `Default`, and decoder for valid initial state.                     |
| Mutation     | Check setters, trait methods, mutable views, callbacks, and shared access for ways to bypass checks. |
| Failure      | Check the state that other code can observe after an error or during unwinding.                      |
| Destruction  | Check the drop order and cleanup of partially initialized state.                                     |

Check that each returned reference stays valid for its lifetime.
Check that memory safety holds when a caller forgets a value. [`mem::forget`](https://doc.rust-lang.org/std/mem/fn.forget.html)
If an error must preserve the old value, validate before mutation or restore the old value on error.

Keep each `unsafe` block small.
Use a `// SAFETY:` comment to show which check or invariant satisfies each safety condition.
For a public `unsafe fn`, document the caller obligations under `# Safety`. [Safety comments](https://std-dev-guide.rust-lang.org/policy/safety-comments.html)

## Review

Keep explanations of sound paths in your reasoning unless the user requests them.
For each concrete problem, report its location, violated invariant, consequence, and correction.
End the report after the last finding.
If each path meets the safety conditions, report that you found no safety boundary problems.
