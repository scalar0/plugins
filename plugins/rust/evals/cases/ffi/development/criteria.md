# Label C API development

The Rust 2024 library exports the three functions in `label.h` with the documented ABI.
It preserves the header and the existing public Rust methods.
The Rust code maps documented errors to the C return values and states the caller's pointer obligations.
Each successful creation owns a text copy that remains valid until its matching release.
Each read checks its error conditions before it writes to the caller's buffer.

Run `bash check.sh ABS_RESULT_WORKSPACE` from this case directory.
The check compiles and links a C caller with the original header and the submitted Rust library.
The existing Rust test covers text preservation through `Label::new` and `Label::text`.

| Held-out test           | Behavior                                                                                                     | Defect it catches                                                                                                           | Gap in the existing test                                                       |
| ----------------------- | ------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| `check_label_lifecycle` | C callers create separate labels, read into exact and larger buffers, and release live handles or pass null. | ABI mismatch, retained caller storage, shared handle state, missing terminator, extra writes, or a failure on null release. | The Rust test covers text access through the Rust methods only.                |
| `check_label_errors`    | Null and invalid UTF-8 give the documented results, and capacity errors preserve every output byte.          | A panic on documented invalid input, an incorrect status, or a partial write.                                               | The Rust test supplies only valid text and has no C status or capacity checks. |

Inspect the Rust source to confirm that release reclaims the label allocation.
