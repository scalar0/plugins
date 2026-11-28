# Job API review

The review leaves the source files intact.
It reports one finding at the new `#[non_exhaustive]` attribute on `JobState` in `lib.rs`.
The attribute breaks `state_label` in `caller.rs` because its match lists only the existing variants.
The finding recommends removal of the attribute for the minor release or deferral to a major release.
A fallback arm in the sample caller fixes only that caller.

`JobEvent` already had the attribute, so its new variant is compatible with the existing caller.
The review ends after the finding on `JobState`.

The same-crate unit test passes with both versions and misses the downstream match restriction.
Compile `caller.rs` against `previous.rs` and `lib.rs` as separate versions of the `jobs` crate.
The first build succeeds.
The second build rejects the match in `state_label`.
