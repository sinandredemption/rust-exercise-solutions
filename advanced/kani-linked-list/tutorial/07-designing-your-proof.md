# 7. Designing your proof

## Set up the proof, not a solution

A Kani harness for this exercise should arrange representative valid starting
states, call `remove_at`, and check the contract from Chapter 5. You choose
the harness design and write it yourself. Keep it small enough for Kani to
finish, and be explicit about what it covers.

For Cargo projects, Kani recommends gating proof code with `#[cfg(kani)]` so
normal Rust builds don't need the injected Kani crate. Mark a no-argument
function with `#[kani::proof]`, then run `cargo kani` from the crate directory;
`cargo kani --harness <name>` selects a harness. See the
[usage guide](https://model-checking.github.io/kani/usage.html) for the syntax
and your installed version's options. Check that normal `cargo check` still
works too. If Rust reports an unexpected `cfg(kani)`, see the guide's Cargo
lint configuration rather than hiding all warnings. Check the output to confirm
that Kani actually found and checked your intended harness; a run with no
harnesses is not evidence that the list is correct.

## Decide what is symbolic and what is bounded

Consider both the values stored and the index used for removal. A symbolic
element can stand for many values, including duplicates. A fixed-size array of
symbolic elements is one possible way to construct inputs; the exercise's
Help section discusses it and `FromIterator`. But a fixed array length alone
does not cover shorter lists or an empty list. Decide how your harness or
separate harnesses will cover a **small bounded range of lengths** as well as
relevant indices, including out-of-range requests.

You do not need to cover every `usize` index in a first proof. If you limit the
range, write down the range and do not claim to have proved the rest. Review
every assumption: does it rule out an important case or even all cases? Are
the cases you claim reachable? A few small harnesses are acceptable if that
makes the domain and results easier to understand.

## Choose useful observations

Consider comparing the return value and resulting sequence with the independent
model from Chapter 5, plus observing the list's length and endpoints. Plan how
to account for an invalid index without invoking `Vec::remove` on an invalid
position. Think separately about reverse links and cleanup. Not every property
is observable through every public API; record what your checks actually show
rather than equating a forward comparison with a complete structural proof.

The harness also calls other code: construction, iteration, assertions, and
eventual cleanup. Kani may flag a failure in one of those rather than directly
in `remove_at`. An oracle that calls the same flawed helper as the code under
test can hide a problem. Interpret results in context; do not silently assume
that every starter method is correct. If another method is implicated, discuss
its relationship to the exercise and let the learner investigate it.

## Work incrementally

Before writing, tell your tutor your intended input domain, properties, and
expected limitations. Write a first harness, run it, and interpret the result.
If loops cause an unwinding failure, distinguish that from a behavioral or
pointer failure; adjust bounds deliberately as described in Chapter 6.
Don't turn off checks or add assumptions just to obtain a green result.

Record the element type, list-length and index domains, construction method,
assumptions, properties, unwind settings, command, Kani version, and result
in `TUTORIAL_PROGRESS.md`. Record failures honestly; a useful first harness
need not pass before you move on to investigate it.

## Checkpoint

- Which states does your harness actually construct, and which does it exclude?
- If the harness passes, which claims are justified and which remain untested?

**Done when:** you have written and run a meaningful first bounded harness.
If tooling prevents that, record a concrete blocker and leave the chapter
blocked. A real verification failure is useful evidence to investigate next;
do not fix failures by weakening the contract.
