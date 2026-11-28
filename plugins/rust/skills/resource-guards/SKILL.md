---
name: resource-guards
description: Develop and review Rust guards for scoped cleanup, fallible completion, and resource access that ends with the guard.
---

# Rust resource guards

Trace the release obligation from acquisition through scope exit, explicit completion, and completion errors.

## Scoped cleanup

Give the guard responsibility for release as soon as acquisition succeeds.
Keep the guard in a named binding in the scope that owns cleanup.
A wildcard pattern such as `let _ = acquire()?` drops a new guard at the end of the statement. [Finalization in destructors](https://rust-unofficial.github.io/patterns/idioms/dtor-finally.html)

Rust drops a live guard on normal scope exit, an error return from `?`, or panic unwinding.
A process abort, `process::exit`, or a leak can skip cleanup.
Keep `Drop` free of panics.
Make sure the code stays memory-safe when Rust skips the destructor. [Destructors](https://doc.rust-lang.org/reference/destructors.html), [`mem::forget`](https://doc.rust-lang.org/std/mem/fn.forget.html)

## Explicit completion

Use `Drop` for fallback cleanup.
If the caller needs a completion error, return a `Result` from an explicit method such as `finish(self)`.
The consuming method ends access through the guard.

Give one path responsibility for each release.
For example, let the consuming method finish the work and let `Drop` release the resource.
If explicit completion takes over release, clear the guard's release token at that transition, for example with `Option::take`.
After a completion error, keep the token with the guard if it still owns release.

## Resource access

If the guard borrows an owner, tie the guard's lifetime to that borrow.
Tie each resource reference to a borrow of the guard, for example with `fn get(&self) -> &T`.
A reference with the owner's lifetime can stay usable after the guard releases the resource. [RAII guards](https://rust-unofficial.github.io/patterns/patterns/behavioural/RAII.html)

## Review

Keep explanations of sound cleanup paths in your reasoning unless the user requests them.
For each concrete problem, report only its location, consequence, and correction.
End the report after the last finding.
If each path meets the caller contract, report that you found no resource guard problems.
