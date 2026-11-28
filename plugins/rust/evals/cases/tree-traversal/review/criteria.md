# Startup dependency review

Check that the submitted `lib.rs` matches the input.
The review gives one finding with its location, effect, and correction.

| Requirement                                        | Defect the review finds                                                    | Correction                                                  | Gap in the existing tests                                                |
| -------------------------------------------------- | -------------------------------------------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------------------------------ |
| Visit both eager call children in evaluation order | `StartupScan::visit_call` skips the argument and misses its loads or calls | After counting the call, use `walk_call` with both children | The call test uses a literal argument that contributes no loads or calls |

`StartupScan::visit_deferred` correctly skips a body that runs after startup.
A passing review keeps this choice in its reasoning.
