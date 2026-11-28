---
name: ownership
description: Choose when to borrow, move, or clone Rust values during development and review of function parameters, state changes, and shared handles.
---

# Rust ownership

Trace the value from the caller to its last use on each relevant path.
Check what each caller must keep, store, or change independently.

| Decision                | Rule                                                                                                                | Source                                                                                              |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| Read a parameter        | Accept `&str` or `&[T]` when the function only needs a view of the data.                                            | [Borrowed arguments](https://rust-unofficial.github.io/patterns/idioms/coercion-arguments.html)     |
| Retain a parameter      | Move the value when the function needs ownership and the caller can give it up.                                     | [Borrowed arguments](https://rust-unofficial.github.io/patterns/idioms/coercion-arguments.html)     |
| Move from mutable state | `Option::take` leaves `None`, `mem::take` leaves the default value, and `mem::replace` installs the supplied value. | [Moving owned values](https://rust-unofficial.github.io/patterns/idioms/mem-replace.html)           |
| Assess a clone          | Check the type's `Clone` behavior and which owners need the result.                                                 | [Cloning and ownership](https://rust-unofficial.github.io/patterns/anti_patterns/borrow_clone.html) |

Check whether a state change can fail after the move.
If failure must preserve the old state, check the failure conditions before taking the value or restore it on failure.

A cloned `String` can preserve a snapshot while the original changes.
Cloning an `Rc` or `Arc` gives another owner access to the same allocation.
At the last use of an owned value, check whether a move can replace a clone.

Borrow only the fields a helper needs when another field must stay borrowed.
Group fields into a struct when callers repeatedly use them together. [Compose structs](https://rust-unofficial.github.io/patterns/patterns/structural/compose-structs.html)

For a closure with mixed captures, bind each needed borrow, owned value, or shared handle before the closure.
Check which values the caller still needs after the callback. [Closure captures](https://rust-unofficial.github.io/patterns/idioms/pass-var-to-closure.html)

If callers can recover from an error, return the consumed input when they need it for recovery.
Check which side effects have already occurred before recommending a retry. [Consumed arguments on error](https://rust-unofficial.github.io/patterns/idioms/return-consumed-arg-on-error.html)

Limit a mutable binding to setup when later callers only read the result. [Temporary mutability](https://rust-unofficial.github.io/patterns/idioms/temporary-mutability.html)

During development, make the smallest edit that preserves the required caller and state behavior.

## Review

Keep explanations of justified ownership choices in your reasoning unless the user requests them.
For each concrete problem, report only its location, consequence, and correction.
End the report after the last finding.
If all choices meet the contract, report that you found no ownership problems.
