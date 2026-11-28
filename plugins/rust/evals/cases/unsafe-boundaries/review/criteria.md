# Channel label review

The source stays intact.
One finding locates the mutable byte view in `ChannelLabel::bytes_mut`.
The view admits safe changes that violate the UTF-8 invariant.
The unchecked conversion in `as_str` can then cause undefined behavior.
The correction restricts byte updates to a checked path that preserves the prior label on error.
The existing `replace` method provides such a path.

`ChannelLabel::new` is the sound control because it validates the initial bytes.
A passing review omits commentary about this control.

The label must contain valid UTF-8 after each safe edit.
Compilation accepts the unrestricted mutable byte view, and the input has no test for that path.
Score the finding by static inspection. [Unchecked UTF-8 conversion](https://doc.rust-lang.org/std/str/fn.from_utf8_unchecked.html#safety)
