# Import qualification

The change preserves the public API.
The rewrite accepts an owned expression and returns the rewritten expression.
Run `bash check.sh ABS_RESULT_WORKSPACE` from this case directory.

| Held-out test                               | Behavior                                                           | Defect it catches                                                    | Gap in the existing test                        |
| ------------------------------------------- | ------------------------------------------------------------------ | -------------------------------------------------------------------- | ----------------------------------------------- |
| `qualifies_nested_uses_and_preserves_spans` | Nested qualification preserves spans, other nodes, and child order | A missed callee or argument, lost span, or changed unrelated node    | A root name has no children or unrelated nodes  |
| `uses_the_correct_scope_for_each_child`     | Each use sees the scope of its initializer, body, or sibling       | A rewrite of a local use or a missed rewrite outside the local scope | A root name has no bindings or sibling branches |
