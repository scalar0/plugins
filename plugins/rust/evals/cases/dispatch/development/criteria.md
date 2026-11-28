# Label queue development

The existing construction, enqueue, and flush calls still work.
Run `bash check.sh ABS_RESULT_WORKSPACE` from this case directory.

| Held-out test                       | Behavior                                                                                             | Defect it catches                                                           | Existing test gap                                                  |
| ----------------------------------- | ---------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | ------------------------------------------------------------------ |
| `flush_runs_mixed_actions_in_order` | One flush appends labels from a function, a local borrow, and an owned string in registration order. | Early execution, wrong order, or a bound that rejects a required capture    | The existing test queues one plain function with no captured data. |
| `later_flush_runs_only_new_actions` | A later flush runs only new actions after a prior flush and an empty flush.                          | Replay of an action, a consumed queue, or loss of a newly registered action | The existing test flushes a new queue once.                        |
