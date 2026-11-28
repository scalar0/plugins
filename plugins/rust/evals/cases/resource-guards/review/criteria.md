# Export slot review

The source stays intact.
One finding locates the explicit release in `Export::finish`.
A successful flush leaves the slot in the guard, so `Drop` adds the same slot to the pool again.
A one-slot pool can then issue two live leases for that slot.
The correction preserves one release on successful finish and one release on a flush error.

`Export::discard` is the sound control because it takes the slot before release.
A passing review omits commentary about this control.

The available slot count must match the number of free slots.
Compilation accepts both releases.
The input has no runtime test for two overlapping checkouts after a successful finish.
