# Edit batch review

The submitted source matches the input.
Report one finding at the undo loop in `apply_batch`.
The loop calls undo in apply order and must use reverse completion order.
After two `Append` edits and a rejection, the first undo removes the newer entry and fails its assertion.
Iterate over `edits[..index]` in reverse order to restore the original list and return the error.

The existing test has one successful edit before rejection, so it cannot distinguish the two orders.
The borrowed command slice is the sound control because it accepts mixed edit types with local borrows for this call.
Keep that control in your reasoning.
End the report after the finding.
