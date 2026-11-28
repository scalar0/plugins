---
source_revision: '36fdd17cdebfffd7af94479a4caa9375e40bde80'
---

# Rust Design Patterns coverage

Each English entry has one primary owner or a reason to keep it as background. [Pinned contents](https://github.com/rust-unofficial/patterns/blob/36fdd17cdebfffd7af94479a4caa9375e40bde80/src/SUMMARY.md)

| Primary owner       | Decision or purpose                                                   | Book entry                                                                                                          |
| ------------------- | --------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| Background          | Scope and reading order                                               | [Introduction](https://rust-unofficial.github.io/patterns/intro.html)                                               |
| Background          | Language selection                                                    | [Translations](https://rust-unofficial.github.io/patterns/translations.html)                                        |
| Background          | Section navigation                                                    | [Idioms](https://rust-unofficial.github.io/patterns/idioms/index.html)                                              |
| [ownership]         | Accept a borrowed view when the caller retains the value              | [Borrowed parameters](https://rust-unofficial.github.io/patterns/idioms/coercion-arguments.html)                    |
| Background          | Use `format!` for a new string or write into an existing buffer       | [String formatting](https://rust-unofficial.github.io/patterns/idioms/concat-format.html)                           |
| [construction]      | Choose the primary creation path                                      | [Constructors](https://rust-unofficial.github.io/patterns/idioms/ctor.html)                                         |
| [construction]      | Offer a canonical valid value                                         | [Default values](https://rust-unofficial.github.io/patterns/idioms/default.html)                                    |
| [public-types]      | Expose a transparent borrowed view only when its API fits the wrapper | [Collection views](https://rust-unofficial.github.io/patterns/idioms/deref.html)                                    |
| [resource-guards]   | Tie cleanup to scope and report fallible completion explicitly        | [Destructor cleanup](https://rust-unofficial.github.io/patterns/idioms/dtor-finally.html)                           |
| [ownership]         | Choose the replacement that may remain                                | [Moving from mutable state](https://rust-unofficial.github.io/patterns/idioms/mem-replace.html)                     |
| [dispatch]          | Select an implementation at runtime while its owner stays in scope    | [Borrowed dynamic dispatch](https://rust-unofficial.github.io/patterns/idioms/on-stack-dyn-dispatch.html)           |
| [ffi]               | Entry point for values that cross a C ABI                             | [FFI idioms](https://rust-unofficial.github.io/patterns/idioms/ffi/intro.html)                                      |
| [ffi]               | Map errors and status values to the header contract                   | [C error conventions](https://rust-unofficial.github.io/patterns/idioms/ffi/errors.html)                            |
| [ffi]               | Check C string validity and the borrow duration                       | [Incoming strings](https://rust-unofficial.github.io/patterns/idioms/ffi/accepting-strings.html)                    |
| [ffi]               | Specify retention, buffer capacity, and release                       | [Outgoing strings](https://rust-unofficial.github.io/patterns/idioms/ffi/passing-strings.html)                      |
| [tree-traversal]    | Supporting reference for linear inputs                                | [Zero-or-one iteration](https://rust-unofficial.github.io/patterns/idioms/option-iter.html)                         |
| [ownership]         | Choose what moves into a callback and what the caller retains         | [Closure captures](https://rust-unofficial.github.io/patterns/idioms/pass-var-to-closure.html)                      |
| [public-types]      | Check downstream construction and pattern matching                    | [Public type extensibility](https://rust-unofficial.github.io/patterns/idioms/priv-extend.html)                     |
| [doc-rs]            | Execute assertions inside example helpers                             | [Doctest setup](https://rust-unofficial.github.io/patterns/idioms/rustdoc-init.html)                                |
| [ownership]         | Limit a mutable binding to its setup                                  | [Temporary mutability](https://rust-unofficial.github.io/patterns/idioms/temporary-mutability.html)                 |
| [ownership]         | Return input when failure permits recovery                            | [Recoverable owned inputs](https://rust-unofficial.github.io/patterns/idioms/return-consumed-arg-on-error.html)     |
| Background          | Section navigation                                                    | [Design patterns](https://rust-unofficial.github.io/patterns/patterns/index.html)                                   |
| Background          | Family navigation                                                     | [Behavioral patterns](https://rust-unofficial.github.io/patterns/patterns/behavioural/intro.html)                   |
| [dispatch]          | Pair deferred actions with their data                                 | [Commands](https://rust-unofficial.github.io/patterns/patterns/behavioural/command.html)                            |
| [tree-traversal]    | Evaluate typed input or a language that callers actually need         | [Interpreters](https://rust-unofficial.github.io/patterns/patterns/behavioural/interpreter.html)                    |
| [public-types]      | Separate domain types and protect their contracts                     | [Newtypes](https://rust-unofficial.github.io/patterns/patterns/behavioural/newtype.html)                            |
| [resource-guards]   | Bind access and cleanup to a guard                                    | [RAII guards](https://rust-unofficial.github.io/patterns/patterns/behavioural/RAII.html)                            |
| [dispatch]          | Select caller-supplied behavior                                       | [Strategies](https://rust-unofficial.github.io/patterns/patterns/behavioural/strategy.html)                         |
| [tree-traversal]    | Share recursive traversal and preserve visit order                    | [Visitors](https://rust-unofficial.github.io/patterns/patterns/behavioural/visitor.html)                            |
| Background          | Family navigation                                                     | [Creational patterns](https://rust-unofficial.github.io/patterns/patterns/creational/intro.html)                    |
| [construction]      | Coordinate options, validation, and ownership                         | [Builders](https://rust-unofficial.github.io/patterns/patterns/creational/builder.html)                             |
| [tree-traversal]    | Rebuild recursive data while preserving required metadata             | [Tree folds](https://rust-unofficial.github.io/patterns/patterns/creational/fold.html)                              |
| Background          | Family navigation                                                     | [Structural patterns](https://rust-unofficial.github.io/patterns/patterns/structural/intro.html)                    |
| [ownership]         | Narrow borrows across groups of fields                                | [Struct composition](https://rust-unofficial.github.io/patterns/patterns/structural/compose-structs.html)           |
| [crate-boundaries]  | Split for a concrete consumer and inspect its dependency graph        | [Small crates](https://rust-unofficial.github.io/patterns/patterns/structural/small-crates.html)                    |
| [unsafe-boundaries] | Enclose the state and operations that share a safety invariant        | [Modules around unsafe code](https://rust-unofficial.github.io/patterns/patterns/structural/unsafe-mods.html)       |
| [dispatch]          | Name repeated bounds that represent one capability                    | [Named trait bounds](https://rust-unofficial.github.io/patterns/patterns/structural/trait-for-bounds.html)          |
| [ffi]               | Entry point for foreign object lifetimes                              | [FFI design patterns](https://rust-unofficial.github.io/patterns/patterns/ffi/intro.html)                           |
| [ffi]               | Define creation, use, and release through the C interface             | [Object-based C APIs](https://rust-unofficial.github.io/patterns/patterns/ffi/export.html)                          |
| [ffi]               | Keep dependent state with its owning handle                           | [FFI wrappers](https://rust-unofficial.github.io/patterns/patterns/ffi/wrappers.html)                               |
| Background          | Section navigation                                                    | [Anti-patterns](https://rust-unofficial.github.io/patterns/anti_patterns/index.html)                                |
| [ownership]         | Trace each owner's later uses                                         | [Clones that silence borrow errors](https://rust-unofficial.github.io/patterns/anti_patterns/borrow_clone.html)     |
| [do-clippy]         | Apply the project's warning policy on its supported toolchain         | [Warning denial](https://rust-unofficial.github.io/patterns/anti_patterns/deny-warnings.html)                       |
| [public-types]      | Check which operations belong in the wrapper's public interface       | [Implicit inheritance through dereferencing](https://rust-unofficial.github.io/patterns/anti_patterns/deref.html)   |
| Background          | Section navigation                                                    | [Functional programming](https://rust-unofficial.github.io/patterns/functional/index.html)                          |
| [tree-traversal]    | Supporting reference for order, early exit, and linear folds          | [Loops and reductions](https://rust-unofficial.github.io/patterns/functional/paradigms.html)                        |
| [public-types]      | Expose methods only on the generic instantiations that support them   | [Type-specific capabilities](https://rust-unofficial.github.io/patterns/functional/generics-type-classes.html)      |
| [tree-traversal]    | Specialist reference for visitors in Serde                            | [Functional optics](https://rust-unofficial.github.io/patterns/functional/optics.html)                              |
| Background          | Index of external resources                                           | [Further reading](https://rust-unofficial.github.io/patterns/additional_resources/index.html)                       |
| Background          | Glossary without a Rust-specific decision                             | [General design principles](https://rust-unofficial.github.io/patterns/additional_resources/design-principles.html) |

[ownership]: skills/ownership/SKILL.md
[construction]: skills/construction/SKILL.md
[public-types]: skills/public-types/SKILL.md
[resource-guards]: skills/resource-guards/SKILL.md
[dispatch]: skills/dispatch/SKILL.md
[ffi]: skills/ffi/SKILL.md
[tree-traversal]: skills/tree-traversal/SKILL.md
[doc-rs]: skills/doc-rs/SKILL.md
[crate-boundaries]: skills/crate-boundaries/SKILL.md
[unsafe-boundaries]: skills/unsafe-boundaries/SKILL.md
[do-clippy]: skills/do-clippy/SKILL.md
