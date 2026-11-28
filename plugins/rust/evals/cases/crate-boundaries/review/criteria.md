# Downstream type mismatch

The source and manifests stay intact.
The report contains one finding.

| Requirement                                                           | Defect caught                                                                                  | Gap in existing checks                                                         |
| --------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| Report the `worker` build failure at `write_ticket` in `src/main.rs`. | The call passes a `TicketId` from `ticket-types` version 1 to a parameter that uses version 2. | Each library builds on its own.                                                |
| Recommend one shared type at the two interfaces.                      | A local alias of either incompatible type keeps the separate type definitions.                 | Compiler output locates the mismatch without selecting a compatible interface. |
| Keep the report to findings in scope.                                 | A report treats the versions of `wire-codec` as an interface defect.                           | The duplicate dependency list includes versions that stay private.             |
