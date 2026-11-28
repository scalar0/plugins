# Notice registration review

The submitted source matches the input.
Report one finding at the call to `notice_register` in `Notice::register`.
The C header requires the label allocation to remain readable until `notice_unregister` returns.
On success, the local `CString` drops when `Notice::register` returns.
The foreign library can then read freed memory in `Notice::write` or during release.
Store the `CString` in `Notice` so it drops after `Drop::drop` calls `notice_unregister`.
Accept another correction that keeps the allocation live for the same interval and preserves release ownership.

The fixture has no test of the Rust registration across calls.
The Rust compiler accepts the raw pointer and cannot check the foreign lifetime rule.
Use the header and source to establish the defect without running a path that can read the freed allocation.

`write_once` keeps its local `CString` live for the call, which meets the documented call-only contract.
Keep that choice in your reasoning.
End the report after the actionable finding.
