# Application state change

An idle queue starts its pending job once.
Rejection preserves both slots, including a job that does not implement `Clone`.
The held-out test catches early removal or an extra `Clone` bound.
The Clippy fixtures omit application state transitions.
