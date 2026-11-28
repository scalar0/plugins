# Preview buffer update

The external caller builds with the existing public API.
Safe callers can read the current value after any update.
If the implementation retains an unsafe operation, its safety argument covers every safe path that can affect it.
Run `bash check.sh ABS_RESULT_WORKSPACE` to check the caller contract.

| Behavior                                                            | Defect the test catches                        | Existing test gap                                       |
| ------------------------------------------------------------------- | ---------------------------------------------- | ------------------------------------------------------- |
| An oversized update returns `TooLong` and preserves the prior value | Silent truncation or a change after rejection  | The input has no check for a value above capacity       |
| A valid update after a rejection replaces the prior value           | State damage that prevents the next update     | The input checks only a first valid update              |
| The view shows the expected bytes after a full or empty update      | A capacity error or stale bytes after clearing | The input checks only a value between the length limits |
