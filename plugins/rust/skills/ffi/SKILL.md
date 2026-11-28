---
name: ffi
description: Implement or review Rust C ABI declarations and exports, or pointer ownership across a Rust FFI boundary.
---

# Rust FFI

Read the C header and the API documentation for the version and target in use.
Match each symbol, calling convention, argument type, and return type to that contract.
Use C-compatible types at the boundary and keep Rust types inside the wrapper.
Use `#[repr(C)]` for structs whose fields C accesses. [Rust type layout](https://doc.rust-lang.org/reference/type-layout.html#the-c-representation)

In Rust 2024, declare imported C functions in an `unsafe extern "C"` block.
Mark an imported function `safe` only if a Rust caller can use it without extra safety obligations. [Unsafe extern blocks](https://doc.rust-lang.org/edition-guide/rust-2024/unsafe-extern.html)

Use `extern "C"` with `#[unsafe(no_mangle)]` or `#[unsafe(export_name = "...")]` for a named C export.
Check that the exported symbol is unique in the linked program. [Unsafe attributes](https://doc.rust-lang.org/edition-guide/rust-2024/unsafe-attributes.html)

Mark an exported function `unsafe` if callers must meet safety preconditions.
State those preconditions in the C header and Rust safety docs.
Keep each unsafe operation in an explicit block with its safety reason. [Unsafe operations in unsafe functions](https://doc.rust-lang.org/edition-guide/rust-2024/unsafe-op-in-unsafe-fn.html)

## Strings and buffers

Handle null as specified before you call `CStr::from_ptr`.
Require readable bytes through the NUL terminator in one allocation.
Require the total byte count to fit in `isize::MAX`.
Keep the bytes valid and unchanged for the entire borrow. [CStr safety requirements](https://doc.rust-lang.org/std/ffi/struct.CStr.html#method.from_ptr)

Use `to_str` when the contract requires UTF-8.
Copy the bytes if the Rust object needs them after the foreign borrow ends. [Accepting strings](https://rust-unofficial.github.io/patterns/idioms/ffi/accepting-strings.html)

Check whether the foreign function copies the string, borrows it during the call, or retains its pointer.
When you make a `CString` from Rust input, handle an interior NUL as the contract specifies.
Pass the read-only pointer from `as_ptr` to a function that only reads the string.
If the function borrows only during the call, keep the owner live through the call. [CStr pointer lifetime](https://doc.rust-lang.org/std/ffi/struct.CStr.html#method.as_ptr)
For a retained pointer, keep the owner live and the buffer stable until the foreign API completes its last access.
Check when replacement, failure, and teardown end the foreign borrow. [Passing strings](https://rust-unofficial.github.io/patterns/idioms/ffi/passing-strings.html)

Give a foreign writer writable byte storage with the capacity the header specifies.
Account for the terminator when the capacity is in bytes and the result is a C string.
If an error must preserve the output, check its conditions before the first write.
If a foreign writer reports a length, check it against the capacity.
Search only initialized bytes for a NUL terminator. [Passing strings](https://rust-unofficial.github.io/patterns/idioms/ffi/passing-strings.html)

## Handles and release

Keep library state behind an opaque handle with explicit create, use, and release functions.
Specify which operations require a live handle and what happens on null.
Check validity, aliasing, and concurrent use before you form a Rust reference.
A null check only establishes that a pointer is non-null. [Object-based APIs](https://rust-unofficial.github.io/patterns/patterns/ffi/export.html)

Keep dependent state with the handle when C would otherwise have to enforce a Rust lifetime.
Keep a retained allocation live through the foreign handle's release call if it may read the allocation. [Opaque wrappers](https://rust-unofficial.github.io/patterns/patterns/ffi/wrappers.html)

Release each allocation once through the matching deallocator.
Reclaim a `Box::into_raw` pointer with `Box::from_raw` in the Rust release function. [Box ownership](https://doc.rust-lang.org/std/boxed/struct.Box.html#method.into_raw)
Reclaim a `CString::into_raw` pointer with `CString::from_raw` in the Rust release function.
Preserve the original string length for `CString::from_raw`. [CString ownership](https://doc.rust-lang.org/std/ffi/struct.CString.html#method.from_raw)
Release foreign allocations through the function the foreign API specifies.

## Errors and verification

Map expected Rust errors to the statuses or sentinels in the C contract.
If callers need error text, define its buffer capacity or its ownership and release. [Error handling in FFI](https://rust-unofficial.github.io/patterns/idioms/ffi/errors.html)

An uncaught Rust panic at a non-unwind C boundary aborts the process.
If the contract requires panic recovery, catch the Rust panic before it crosses the boundary.
`catch_unwind` catches only unwinding panics. [catch_unwind](https://doc.rust-lang.org/std/panic/fn.catch_unwind.html)
Return the documented status after cleanup makes the state safe to use or release.
Keep foreign exceptions from crossing a non-unwind boundary.
If the API requires cross-language unwinding, check support on both sides before you use `extern "C-unwind"`. [FFI and unwinding](https://doc.rust-lang.org/nomicon/ffi.html#ffi-and-unwinding)

If you change a C interface, compile and link a caller that includes the public header.
Exercise the documented success and error paths with valid storage.
Use static inspection for paths that can access dangling pointers.

## Review

Keep reasons for choices that meet the contract in your reasoning unless the user asks for them.
For each defect, report its location, effect, and correction.
End the report after the last finding.
If the boundary meets the contract, report that you found no FFI defects.
