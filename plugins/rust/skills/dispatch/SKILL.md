---
name: dispatch
description: Design or review Rust strategy selection, trait object dispatch, deferred command execution, and repeated callable bounds.
---

# Rust dispatch

Identify who chooses the behavior, when it runs, and who owns the data it needs.

A strategy supplies one part of an existing workflow. [Strategy](https://rust-unofficial.github.io/patterns/patterns/behavioural/strategy.html)

A command carries an action and its data for a later call. [Command](https://rust-unofficial.github.io/patterns/patterns/behavioural/command.html)

| Caller need                                  | Representation                                      |
| -------------------------------------------- | --------------------------------------------------- |
| One concrete type per call                   | Use a generic callable or a generic trait bound.    |
| A fixed set of choices with different data   | Use an enum with data in its variants.              |
| An open set of types that the caller retains | Use `&dyn Trait` or `&mut dyn Trait`.               |
| An open set of types that the API must own   | Use an owned trait object such as `Box<dyn Trait>`. |

Use `FnOnce` when the function calls a closure at most once.
Use `FnMut` when repeated calls need mutable access to captures.
Use `Fn` when calls must use a shared reference to the closure. [Closure call traits](https://doc.rust-lang.org/reference/types/closure.html#call-traits-and-coercions)

Check dyn compatibility before you expose a trait object.
Use `where Self: Sized` on methods that require a concrete type. [Dyn compatibility](https://doc.rust-lang.org/reference/items/traits.html#dyn-compatibility)

## Borrowed dispatch

A borrowed trait object points to existing storage.
Keep the selected value in scope through its last use.
If an owner would drop at the end of a branch, declare the local before the branch.
Initialize only the selected owner and borrow it as a trait object. [On-stack dynamic dispatch](https://rust-unofficial.github.io/patterns/idioms/on-stack-dyn-dispatch.html)

```rust
fn first_nonzero_reading(readings: &[u16], newest_first: bool) -> Option<u16> {
    let mut oldest;
    let mut newest;
    let selected: &mut dyn Iterator<Item = &u16> = if newest_first {
        newest = readings.iter().rev();
        &mut newest
    } else {
        oldest = readings.iter();
        &mut oldest
    };
    selected.copied().find(|reading| *reading != 0)
}
```

## Deferred commands

For a queue that owns an open set of one-shot actions, use `Box<dyn FnOnce(&mut State) + 'a>`.
Consume each action when you call it.

In a struct field, `Box<dyn Trait>` usually defaults to a `'static` bound.
Use `+ 'a` when the box owns an action that borrows caller data for `'a`. [Trait object lifetime bounds](https://doc.rust-lang.org/reference/lifetime-elision.html#default-trait-object-lifetimes)

Add undo only when the caller contract requires it.
Check which actions require undo and in which order.
Check which effects remain after a failure. [Command](https://rust-unofficial.github.io/patterns/patterns/behavioural/command.html)

## Named trait bounds

Name a repeated bound with a trait when it describes one capability.
Use an associated type when each implementation has one output type.
A blanket implementation can let existing callables meet the new bound.
Check whether a blanket implementation would overlap with a caller's own implementation. [Named trait bounds](https://rust-unofficial.github.io/patterns/patterns/structural/trait-for-bounds.html)

## Development

Check the behavior through the caller that selects or queues it.
Check the required call order, number of calls, and lifetime of captured data.

## Review

Keep reasons for justified choices in your reasoning unless the user asks for them.
For each finding, report only its location, consequence, and correction.
End the report after the last finding.
If all choices meet the contract, report that you found no dispatch defects.
