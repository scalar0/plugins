---
name: construction
description: Design or review Rust constructors, Default implementations, and builders for caller compatibility, defaults, and validation.
---

# Rust construction

Read the public construction methods and their callers before you change the API.
Check what callers must supply, what they can omit, and whether they reuse a builder.

## Constructors and defaults

Use an associated `new` function for the primary constructor.
Return a `Result` when the constructor can reject caller input.
Preserve existing signatures when you add a construction path. [Constructors](https://rust-unofficial.github.io/patterns/idioms/ctor.html)

Implement `Default` when the type has a useful valid value without caller input.
Derive `Default` only when the field defaults give that value.
If `new()` and `default()` promise the same value, make one call the other. [The `Default` trait](https://rust-unofficial.github.io/patterns/idioms/default.html)

Use one source for each published default.
Validate caller input with the same code on every public construction path.
Keep fields private if a struct literal could bypass validation.

## Builders

Use a builder when named options or conditional setup make calls clearer.
Expose a builder through `Type::builder()`. [Builder](https://rust-unofficial.github.io/patterns/patterns/creational/builder.html)

Use `build(self)` when the result takes the builder's owned fields.
For fluent calls on a consuming builder, use setters that take and return `self`.
For a reusable builder, use `&mut self` setters and `build(&self)`.
Return `&mut Self` from reusable setters if callers chain them.

Check combinations of options in `build` so callers can set options in any order.
If the builder accepts incomplete input, check for required values in `build`.
If callers correct a failed build, keep the builder's options available.
Check defaults and the changed validation rules through the public construction paths.

## Review

Keep reasons for choices that meet the caller contract in your reasoning unless the user asks for them.
For each defect, report its location, effect, and correction.
End the report after the last finding.
If all paths meet the contract, report that you found no construction defects.
