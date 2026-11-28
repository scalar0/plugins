---
name: tree-traversal
description: Write or review Rust visitors, tree folds, and interpreters for recursive data such as syntax trees.
---

# Rust tree traversal

Check which children the pass must reach and in which order.
Check when the pass can stop.
Start with a recursive `match` when one pass needs no shared walk.

| Outcome                            | Approach             | Source                                                                                          |
| ---------------------------------- | -------------------- | ----------------------------------------------------------------------------------------------- |
| Inspect a tree with several passes | Share a visitor walk | [Visitor](https://rust-unofficial.github.io/patterns/patterns/behavioural/visitor.html)         |
| Return a rebuilt tree              | Use a tree fold      | [Fold](https://rust-unofficial.github.io/patterns/patterns/creational/fold.html)                |
| Evaluate a typed expression        | Use an interpreter   | [Interpreter](https://rust-unofficial.github.io/patterns/patterns/behavioural/interpreter.html) |

## Visitor

Use a `walk_*` helper to match the node and call the visitor hooks on its children.
When an override adds work, call the helper to continue the walk.
Stop at a subtree only when the caller contract permits it.

## Tree fold

Rebuild each parent from its folded children.
Preserve spans, node variants, and child order unless the rewrite requires a change.
Pass the correct scope to each child, including a binding's initializer and body.
If the fold changes shared scope state, restore the parent scope on every return path.

Borrow the tree when the caller keeps it.
When the fold takes ownership, reuse unaffected nodes where possible.

## Interpreter

Define the result for each variant of the typed input.
Pass the environment explicitly when evaluation depends on bindings.
Evaluate only the children that the language rules require, in the required order.
Return errors for inputs that the language rejects.
Add text parsing only when callers need a text interface.

## Related operations

- If child enumeration uses an iterator, use `Option::iter` to include a borrowed optional child.
  Use `if let` for a standalone optional child. [Option iteration](https://rust-unofficial.github.io/patterns/idioms/option-iter.html)
- For a linear reduction within a pass, use `fold` for a full reduction or `try_fold` for early exit.
  Use a loop if it makes order or exit conditions clearer. [Linear reductions](https://rust-unofficial.github.io/patterns/functional/paradigms.html) [Iterator `try_fold`](https://doc.rust-lang.org/std/iter/trait.Iterator.html#method.try_fold)
- For custom Serde deserialization, use a `Visitor` to build the target value while the `Deserializer` handles the format. [Functional optics](https://rust-unofficial.github.io/patterns/functional/optics.html) [Implementing `Deserialize`](https://serde.rs/impl-deserialize.html)

## Review

Keep reasons for justified choices in your reasoning unless the user asks for them.
For each defect, report its location, effect, and correction.
End the report after the last finding.
If the walk meets its contract, report that you found no traversal defects.
