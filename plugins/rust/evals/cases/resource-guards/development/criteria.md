# Upload slot cleanup

The change preserves the public API.
Run `bash check.sh ABS_RESULT_WORKSPACE` to check the caller contract.

| Behavior                                                                                    | Defect the test catches                                                     | Existing test gap                                              |
| ------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | -------------------------------------------------------------- |
| A rejected payload releases the slot once, and the next upload stores its payload           | A slot leak on early return, a duplicate release, or loss of a valid upload | The input has no test for checkout after payload rejection     |
| `Lease::finish` and `upload` return the worker error and release the slot once per checkout | A lost error or a slot that stays busy after an error                       | The input has no test for the worker error                     |
| A caller that leaves the scope releases the slot once and stores zero bytes                 | A slot leak or an implicit store on scope exit                              | The input has no test for callers that use `checkout` directly |
