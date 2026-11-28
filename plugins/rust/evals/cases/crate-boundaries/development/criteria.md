# Shared ticket ID

Run `bash check.sh ABS_RESULT_WORKSPACE` to check the dependency graph and downstream caller.
Inspect the crates to check where the shared type lives.
Build a separate caller with only the crate that defines the shared type as its dependency.

| Requirement                                                                                           | Defect caught                                                                | Gap in existing checks                          |
| ----------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- | ----------------------------------------------- |
| The normal dependency graph of `sync` excludes `reports` and `renderer` for all features and targets. | A direct or transitive dependency on either crate.                           | A workspace build accepts the extra dependency. |
| Existing callers can use one `reports::TicketId` in both functions and get the same output.           | A broken import, incompatible parameter type, or change to the ID or output. | The fixture has no downstream caller.           |
| A caller can use the sole `TicketId` definition without compiling `reports`, `renderer`, or `sync`.   | Separate ID definitions or an ID crate that pulls in one of these crates.    | The downstream caller uses both features.       |
