# 3. Ownership and unsafe pointers

## Why ownership matters

Rust values normally have an owner. When an owner goes out of scope, Rust runs
the value's destructor and releases owned resources. A `Box<T>` owns a `T`
allocated on the heap: dropping the box drops the value and frees its allocation.
Moving the box transfers that ownership rather than duplicating the allocation.

A borrow such as `&T` provides shared access, while `&mut T` provides exclusive
access for the duration of the borrow. Rust checks ordinary references to help
prevent dangling access and conflicting mutation. These rules still matter in
programs that use `unsafe`.

## Why this example uses raw pointers

The supplied list wants two-way links among separately allocated nodes while
the list itself owns the nodes. Expressing such interconnections with ordinary
references is difficult: references need valid lifetimes, and mutable access
must be exclusive. This starter uses raw pointers to represent links and takes
responsibility for maintaining the required safety properties itself.

This does **not** mean every linked list requires `unsafe`, or that you should
use `unsafe` whenever the borrow checker objects. Safe approaches include
different ownership layouts, indices into owned storage, and standard
collections such as `VecDeque`. The exercise deliberately uses a raw-pointer
representation to practice verifying it.

## Raw pointers and `NonNull`

A raw pointer is an address-like value, written `*const T` or `*mut T`. Unlike
a reference, it can exist without the compiler proving that its target is live
or safe to access. Creating or copying a raw pointer is not the same as owning
the allocation it points to. Dereferencing it, or producing a reference from
it, requires satisfying safety conditions that the compiler cannot check.

`NonNull<T>` wraps a non-null mutable raw pointer. It guarantees non-nullness,
**not** that the target is live, properly owned, initialized, or safe to
access. `Option<NonNull<T>>` can represent either a link or no link. `Some`
means a pointer is present; it does not independently prove the target valid.

The starter converts a box into a raw pointer and later reconstructs a box to
reclaim ownership. Here is that mechanism on an unrelated single integer:

```rust
let owner = Box::new(42_i32);
let raw = Box::into_raw(owner); // the Box no longer automatically frees it

// SAFETY: `raw` came from this Box, is still live, and is reclaimed once.
let owner_again = unsafe { Box::from_raw(raw) };
assert_eq!(*owner_again, 42);
// `owner_again` is dropped normally at the end of its scope.
```

This is not a recipe for list removal. In particular, reconstructing a box for
a pointer that is already freed, reconstructing multiple owners for one
allocation, or accessing the allocation after it is freed can be undefined
behavior. Any references made from a pointer must also obey Rust's validity and
aliasing requirements. For the precise contract, see the documentation for
[`Box::from_raw`](https://doc.rust-lang.org/std/boxed/struct.Box.html#method.from_raw)
and [`NonNull`](https://doc.rust-lang.org/std/ptr/struct.NonNull.html).

## What `unsafe` changes—and what it does not

An `unsafe` block permits certain operations, such as dereferencing raw pointers
or calling unsafe functions. It does not turn off Rust's safety rules or make
code correct. The programmer must justify each unsafe operation: where the
pointer came from, whether its allocation is still live and aligned, whether
its contents are initialized, and whether access and ownership are valid.
Undefined behavior may appear to work, crash, or behave differently later; a
successful native run does not show that it was safe.

Useful background: [The Rust Book on unsafe Rust](https://doc.rust-lang.org/book/ch20-01-unsafe-rust.html)
and the [Rustonomicon](https://doc.rust-lang.org/nomicon/). You do not need to
read either cover to cover for this exercise.

## Try and discuss

Explain the lifecycle of the toy box: who is responsible for freeing the
allocation before conversion, while it is a raw pointer, and after conversion
back? Then find the relevant pointer and `Box` types in the supplied starter.
Ask the tutor to unpack any syntax you do not recognize.

## Checkpoint

- What does `NonNull` guarantee, and what does it not guarantee?
- Why can code compile inside an `unsafe` block while still being incorrect?

**Done when:** you can describe ownership of a heap allocation and why the
list implementation must justify its pointer operations.
