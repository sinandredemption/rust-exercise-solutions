# 4. Reading the supplied code

The starter is real Rust with several ideas packed together. You are not
expected to know all of them at first. Use this chapter as a map; pause at any
unfamiliar line and ask the tutor to explain the language feature without
diagnosing the exercise for you.

## Types and fields

Find the `Link<T>` type alias. An alias gives an existing type a shorter name;
it does not create an allocation. Here it combines `Option`, `NonNull`, and
the node type. `T` is a generic element type: the same list structure can hold
different types, subject to bounds on particular methods or trait impls.

Find the list's first and last links and `len`, then the node's previous link,
next link, and `elem`. Compare them with your Chapter 2 drawing. The list is
responsible for its nodes even though its links are not themselves owning boxes.

`Option<T>` is either `Some(value)` or `None`. When a function returns an
`Option`, the `?` operator extracts a `Some` value or returns `None` early from
that function. This matters for reasoning about control flow: read what happens
*before* an early return as well as what happens afterward.

## A few syntax landmarks

- `impl<T> DoublyLinkedList<T>` groups methods for lists of any element type
  `T`. An `impl` for a trait, such as `Default`, instead defines how this type
  participates in that trait's behavior. A `where` clause states extra bounds
  needed by a particular implementation; for example, formatting elements
  requires their type to support formatting.
- `match` chooses a branch based on a value's shape. `Some(pointer)` both
  matches the present case and gives the contained pointer a local name;
  `None` matches the absent case. `while let` repeatedly matches until the
  pattern no longer applies. Ask your tutor to demonstrate these with a small
  unrelated `Option` if the syntax is new.
- `NonNull::as_ptr` exposes the wrapped raw pointer. `as_ref` and `as_mut`
  create references to the target, so their unsafe preconditions matter even
  when the wrapper itself is non-null. A copied pointer is another way to
  address the same node, not a second node or a second right to own it.
- A lifetime such as `'a` names a relationship between borrows, not the time
  at which a value is allocated. In the borrowed iterator implementation, it
  connects the references produced by the iterator to the borrowed list.
  The borrower cannot freely mutate or destroy the list while those references
  are still in use.

You do not need to memorize every trait or lifetime rule before continuing.
Work through one line with the tutor when it becomes relevant.

## Construction and endpoint operations

Read `new`, then trace a push into an empty list and another push into a
nonempty one. Mark where a heap allocation originates, how a link obtains an
address, and which list fields may change. Repeat with an endpoint pop: trace
what happens to a node's ownership and what the caller receives. Don't assume
that the supplied code is already correct simply because it has a name or
because a simple test passes.

`&self` permits shared access; `&mut self` requires exclusive access for the
call. Compare the return types of `front` and `front_mut`. A returned reference
is a borrow of an existing element, not a new owned copy. Ask the tutor about
any lifetime or method-call syntax that is unclear.

## Iteration, traits, and cleanup

`iter` and the `IntoIterator` implementations let callers traverse values. The
starter uses a `Vec` as part of its iterator implementation; an iterator is a
way to produce values one at a time, even if its implementation first collects
them. One `IntoIterator` implementation consumes the list and yields owned
values; another borrows the list and yields references. `FromIterator` builds
a list from a sequence. `Debug` supports formatting, and `PartialEq` defines
equality for this type when element types support it.

`Drop` runs when the list is dropped and is responsible for cleanup. Its use of
other operations means a defect can surface during cleanup, not necessarily at
the line that first made the state inconsistent. An iterator or equality check
also depends on the links it traverses; it is not an independent guarantee that
the list structure is valid. In particular, a forward traversal alone does not
validate every backward link.

## Trace, don't repair yet

Read the supplied unit test and describe the public operations it exercises.
Then trace `remove_at` at a high level: how does it find a candidate, and what
state does it touch? Identify places where `?` can return early and where an
unsafe operation requires a justification. **Do not assume those observations
are bugs or try to fix them yet.** The next chapter defines the expected
behavior independently before you use Kani to investigate.

## Checkpoint

- What is the distinction between an owned element and a borrowed element when
  iterating?
- Why must an early return or cleanup path be considered in an unsafe data
  structure, even when the ordinary path looks reasonable?

**Done when:** you can use the source as a map from the diagram to Rust types,
describe node ownership, and explain the roles of the major methods and traits.
