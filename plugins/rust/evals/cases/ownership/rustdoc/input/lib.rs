#![deny(rustdoc::broken_intra_doc_links)]

/// State of a queued task.
pub struct Status;

/// Get the worker's [State].
pub fn status() -> Status {
    Status
}
