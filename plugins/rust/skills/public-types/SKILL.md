---
name: public-types
description: Design or review Rust public types for domain identity, borrowed views, extensibility, and type-specific operations.
---

# Rust public types

Identify how callers must be able to construct, mutate, match, and use a value.
For an existing API, check the calls that worked before the change.

## Identity and borrowed views

Use a newtype with a private field when values with the same representation must have distinct types. [Newtype](https://rust-unofficial.github.io/patterns/patterns/behavioural/newtype.html)
Check that every public constructor, conversion, and mutation path preserves the invariant.
Include `From`, `Default`, and deserialization implementations in this check.
Use a fallible constructor or `TryFrom` when raw input can fail validation.

Expose a read-only view through an accessor such as `as_str` or `as_slice`.
Use `&str` or `&[T]` in public signatures that only need the borrowed view. [Borrowed types for arguments](https://rust-unofficial.github.io/patterns/idioms/coercion-arguments.html)

Use `Deref` for a cheap, infallible view when the wrapper behaves like the target. [Collections as smart pointers](https://rust-unofficial.github.io/patterns/idioms/deref.html)
Treat implicit coercions and borrowed target methods as part of the public API. [Deref](https://doc.rust-lang.org/std/ops/trait.Deref.html#when-to-implement-deref-or-derefmut)
Expose a mutable view only if every operation on that view preserves the invariant.
Use a trait or forward selected methods when distinct types share behavior. [Deref polymorphism](https://rust-unofficial.github.io/patterns/anti_patterns/deref.html)

## Extensibility and capabilities

Keep fields private to control construction and give the implementation room to change. [Visibility and privacy](https://doc.rust-lang.org/reference/visibility-and-privacy.html)
Mark new public types or variants with `#[non_exhaustive]` when callers must allow more fields or variants. [Privacy for extensibility](https://rust-unofficial.github.io/patterns/idioms/priv-extend.html)
The attribute blocks direct construction of an annotated struct or variant outside the defining crate.
External patterns for these structs and variants require `..`.
An external `match` on a non-exhaustive enum needs a catch-all arm. [The Rust Reference](https://doc.rust-lang.org/reference/attributes/type_system.html#the-non_exhaustive-attribute)
Before adding the attribute to an existing public type, check which external constructions and patterns it would break. [Cargo SemVer compatibility](https://doc.rust-lang.org/cargo/reference/semver.html#major-adding-non_exhaustive-to-an-existing-enum-variant-or-struct-with-no-private-fields)

Put shared methods in a generic `impl` block.
Put a capability on the concrete type that supports it, such as `impl Connection<Open>`. [Generics as type classes](https://rust-unofficial.github.io/patterns/functional/generics-type-classes.html)
When a bound describes the capability, put the method in a bounded `impl`. [Implementations](https://doc.rust-lang.org/reference/items/implementations.html#inherent-implementations)

## Verification and review

Compile downstream calls to check which operations the public API permits or rejects.
For a compatibility check, compile the same caller against both versions.

Report each actionable finding with its location, consequence for callers, and correction.
Keep explanations of justified API choices in your reasoning unless the user requests them.
End the report after the last finding.
If you find no actionable issues, say so.
