# Tutorial Progress

This log is local to `advanced/kani-linked-list/`. The learner has written harnesses
and made changes to the supplied list implementation.

**Project status: complete**, as decided by the learner against the original exercise scope.
The verification scope and playback limitation are recorded below; completion is not a
claim of unrestricted correctness or memory safety.

## Chapter checklist

| # | Chapter | Status | Highest hint level | Notes |
|---|---|---|---|---|
| 1 | Orientation and setup | done | | Kani 0.68.0 set up in WSL; starter unchanged; remove_at(0) trace settled |
| 2 | A picture of a linked list | done | | Understood that a forward-only traversal can miss inconsistent backward links |
| 3 | Ownership and unsafe pointers | done | none | Box ownership, NonNull and unsafe discussed |
| 4 | Reading the supplied code | done | none | Discussed consuming versus borrowing iteration and cleanup |
| 5 | A contract for removal | done | none | In-range and out-of-range behavior and limits of sequence checks discussed |
| 6 | Kani fundamentals | done | none | Discussed symbolic domains, assumptions, checks and unwinding; toy not run |
| 7 | Designing your proof | done | 2 | Concrete first harness written and run; failed return-value assertion |
| 8 | Failures and playback | done | 2 | Interpreted failures and printed playback; native playback crashed |
| 9 | Repair and safety review | in progress | | Learner has attempted repairs; safety review ongoing |
| 10 | Verification and reflection | not started | | |

Status values: `not started` / `in progress` / `blocked` / `done`.

## Current chapter: 9 — Repair and safety review

- Goal in plain language: review learner repairs and unsafe invariants alongside proof scope.
- What's been attempted: Chapters 1–8 are complete; learner has begun repairs and safety review.
- Open questions / misconceptions to revisit: the learner is new to Rust,
  linked lists, unsafe code, and Kani; explain prerequisites as they arise.
- Environment: installed in WSL on 2026-11-12 with `cargo install --locked
  kani-verifier --version 0.68.0` and `cargo kani setup`. `cargo kani --version`
  reports Kani 0.68.0 and CBMC 6.11.0; the setup installed the nightly
  `nightly-2026-08-21` toolchain. `cargo check` passes with the one unused-import
  warning in the empty `proofs` module.

## Proof and testing notes

- Kani version and setup: not checked in a learning session.
- `prove_remove_at`: concrete `i32` values `[1, 2]`, constructed using `push_back`,
  one removal at index 0, no assumptions or explicit unwind bound. Checks return value,
  length and front value; no second removal yet. Other lengths, indices, values and
  reverse links are not covered.
- Kani 0.68.0: `cargo kani --harness prove_remove_at` failed the return-value assertion
  at `src/lib.rs:275` (1 of 391 checks failed; 13 unreachable). The run is not a proof;
  later checks must not be interpreted as demonstrating safe post-removal behavior.
  No playback or native test was run.
- Updated `prove_remove_at`: symbolic initial length 0–4 and in-range indices, deterministic
  `u8` values, `push_back` construction, repeated removals compared with a `Vec`; checks
  return values and lengths, not the remaining sequence or reverse links. With unwind 6,
  `cargo kani --harness prove_remove_at --output-format terse` failed both assertions
  (2 of 583 checks failed; 10 unreachable). No successful proof; Kani warned about
  unsupported constructs if reachable. No playback or native test was run.
- Learner requested concrete playback in print mode: the return-value case used initial
  length 4 and index 3; the length case used initial length 4 and index 1. These were
  separate generated cases, printed only, not saved in source or executed.
- After learner edits, playback for initial length 4 and indices 3, 2, 1, 0 was saved by
  the learner and executed natively; it terminated with SIGSEGV. Do not rerun natively
  to demonstrate suspected UB. A model-level Kani run reported subtraction overflow in
  `pop_front` at `src/lib.rs:94` and deallocated-object dereferences at lines 82 and 84
  (3 of 645 failed; 4 unreachable). This does not establish that each failure has the same path.
- 2026-11-29: After further learner edits, Kani 0.68.0 `cargo kani --harness prove_remove_at
  --output-format terse` succeeded (0 of 661 failed; 10 unreachable), unwind 6. The harness
  uses initial lengths 0–4, deterministic `u8` values, `push_back` construction, and symbolic
  indices assumed valid at each step. It checks returned values and lengths against a `Vec`;
  the sequence comparison is commented out. Invalid indices, arbitrary values/types, backward
  links and unrestricted operation sequences are not established. Unsupported constructs were
  warned about if reachable; the successful run does not establish all Rust aliasing safety.
- Later on 2026-11-29, learner reports Kani succeeded after removing the conditional length
  decrement guards and enabling the forward sequence comparison at `src/lib.rs:317`.
  The enabled assertion was inspected; this later run has not been independently repeated.
  Forward comparison still does not check backward links, invalid indices, arbitrary values,
  or general aliasing safety.
- Learner reports `prove_remove_at_invalid` succeeded with unwind 6: initial lengths 0–4,
  deterministic values and symbolic `usize` indices assumed at least the initial length;
  checks `None`, length and forward sequence equality; not backward links. The learner
  reports a successful rerun with the length check; it has not been independently repeated.

## Concept log

- Chapter 7 highest hint level: 2 (named relevant APIs during harness review).
- `Box::from_raw` takes ownership of the allocation. Dropping the `Box` frees it.
  Raw pointers are `Copy` and unchecked, so the compiler does not stop other copies of the address.
- `remove_at(0)`: B is the head, so `to_remove.prev?` (line 160) always returns early.
  On that path B is freed, while `DoublyLinkedList.first` and `C.prev` still point to it.
  The learner identified this as a use-after-free risk for the next read.
- Holder rule: redirect every pointer to a node before freeing it. After removing the head,
  `first` should point to C and `C.prev` should be `None`.
- Harness focus: check the list's state after `remove_at(0)` returns, not only the return value.
- Supplied vs yours: the starter `DoublyLinkedList` stays unchanged. The learner's work is the
  `proofs` module, which is currently an empty `todo`.
- Chapter 2 checkpoint: a forward-only walk can miss a broken `prev` link because it checks
  only the `next` direction.
- Chapter 3: `NonNull` guarantees non-nullness, not a live allocation; `unsafe` permits
  additional operations but does not disable borrow checking of ordinary references.
- Chapter 4: consuming iteration moves the list; borrowing iteration leaves it available
  after the borrow ends. Cleanup can access or free an already-freed allocation.
- Chapter 5: an out-of-range removal returns `None` and leaves the list unchanged; matching
  a sequence alone does not establish pointer safety.
- Chapter 6: assumptions restrict modeled executions; assertions express claims. Unwinding
  bounds also apply to loops in called functions; a failed unwinding check is incomplete evidence.
  The toy example was discussed but not run.

## Session history

- 2026-11-04: Created the tutorial and tutor guidance; the exercise has not begun.
- 2026-11-19: Revision session. Traced the early return in `remove_at(0)` and the dangling
  `first` and `C.prev` pointers through guided questions. No harness written yet.
- 2026-11-20: Completed Chapter 2's visual invariants checkpoint. Chapters 1 and 2 are done;
  beginning Chapter 3.
- 2026-11-22: Completed Chapter 3 checkpoints and advanced to Chapter 4 with learner agreement.
- 2026-11-22: Discussed iteration and cleanup; advanced to Chapter 5 with learner agreement.
- 2026-11-22: Discussed the removal contract; advanced to Chapter 6 with learner agreement.
- 2026-11-23: Discussed symbolic inputs and unwinding; advanced to Chapter 7 at learner request.
- 2026-11-24: Learner wrote a first concrete harness; Kani reported a failed return-value
  assertion. Chapter 7 remains in progress pending discussion of the result and scope.
- 2026-11-25: Learner ran the harness and explained the early `None`; advanced to Chapter 8
  with learner agreement. Playback has not been attempted.
- 2026-11-27: Learner expanded the harness; Kani reported failed return-value and length
  assertions after setting an explicit unwinding bound.
- 2026-11-28: Inspected printed playback cases; learner connected the last-element failure
  to the early-return path. The length failure remains to investigate.
- 2026-11-28: Learner attempted a repair and ran generated playback, which crashed. Kani
  reported cleanup-related safety and overflow failures; investigate without native replay.
- 2026-11-29: Learner reported a successful verification after further edits; reproduced
  with Kani. Discuss scope and repair reasoning before marking further chapters complete.
- 2026-11-29: Learner requested completion against the original exercise scope. Project
  marked complete; bounded verification and native playback limitations remain as noted.
