# 5. A contract for removal

## Behavior before implementation

A *contract* describes what an operation promises, independently of how it
works internally. For this exercise, interpret `remove_at(index)` as removing
the element at the **zero-based** position `index`:

- If the index is in range, return that element in `Some`, remove exactly that
  element, and keep the remaining elements in their original relative order.
- If the index is out of range, return `None` and leave the list unchanged.
- The reported length, emptiness, endpoints, links, and ownership must remain
  consistent with the resulting sequence. Dropping the list must remain safe.

The upstream exercise demonstrates an in-range removal and an out-of-range
request; the points above make the implied sequence behavior explicit for this
learning guide. This contract does not prescribe pointer operations or require
your implementation to match a reference solution.

## Turn a contract into cases

An index is valid when it is less than the list length. Think about empty,
one-element, and longer lists; removal at the front, interior, and back; and
indices at and beyond the first invalid index. Also consider repeated values:
removing a position is not the same thing as removing the first occurrence of a
value. An out-of-range index can be much larger than the list, too.

For each situation, describe the return value, sequence, length, and endpoints
before and after. Ask what observations would detect incorrect behavior, and
what observations might still miss a broken backward link or ownership problem.
You are designing what to check, not predicting what the supplied method does.

## A separate model

An *oracle* is a source of expected results independent of the implementation
under test. A `Vec` can represent the same ordered values without using this
list's pointer links. Its `remove` method panics for an out-of-range index, so
any comparison with the list must account for the different out-of-range
contract. Using the list itself to compute its own expected answer would not
be an independent comparison.

An oracle for values and order still does not by itself prove pointer safety,
correct cleanup, or agreement of every backward link. You will need to think
about what the proof observes, the checks Kani performs, and the operations
used to construct and inspect a list.

## Try and discuss

Write a small table of your own example inputs and the **expected** outputs
from the contract. Include both valid and invalid indices. Explain what you
would check on the remaining list and why checking only the returned value
would be too weak. Do not repair the code yet.

## Checkpoint

- What should an invalid index do, and how is that different from `Vec::remove`?
- Can matching the sequence alone establish that an unsafe list is sound? Why?

**Done when:** you can describe the contract and meaningful cases independently
of the starter's implementation.
