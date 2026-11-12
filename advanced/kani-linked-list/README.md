# Verifying a linked list with Kani

This is a guided learning companion to the Ferrous Systems exercise
[Verifying Data Structures with Kani](https://rust-exercises.ferrous-systems.com/latest/book/advanced/kani-linked-list).
The exercise supplies a doubly linked list; your job is to understand it, use
Kani to investigate `remove_at`, and repair what you discover. You are **not**
expected to implement a linked list from scratch.

Start with [Chapter 1](tutorial/01-orientation-and-setup.md). Work through the
chapters in order, writing the exercise code yourself with an AI agent as your
tutor. `AGENTS.md` describes how that tutor should help; `TUTORIAL_PROGRESS.md`
lets a later session pick up where you left off.

## Chapters

| # | Chapter | What you will learn |
|---|---|---|
| 1 | [Orientation and setup](tutorial/01-orientation-and-setup.md) | Create the supplied starter project and prepare Kani. |
| 2 | [A picture of a linked list](tutorial/02-list-mental-model.md) | Nodes, links, endpoints, and structural invariants. |
| 3 | [Ownership and unsafe pointers](tutorial/03-ownership-and-unsafe.md) | Why this representation uses `unsafe` and what it requires of us. |
| 4 | [Reading the supplied code](tutorial/04-reading-the-starter.md) | Trace the types, operations, iteration, and cleanup. |
| 5 | [A contract for removal](tutorial/05-removal-contract.md) | Describe what `remove_at` should do before fixing it. |
| 6 | [Kani fundamentals](tutorial/06-kani-fundamentals.md) | Harnesses, symbolic values, assumptions, and bounded verification. |
| 7 | [Designing your proof](tutorial/07-designing-your-proof.md) | Build and evaluate a useful bounded proof of removal. |
| 8 | [Failures and playback](tutorial/08-failures-and-playback.md) | Interpret Kani's results and preserve useful counterexamples. |
| 9 | [Repair and safety review](tutorial/09-repair-and-safety-review.md) | Make and reason about your own changes to the supplied code. |
| 10 | [Verification and reflection](tutorial/10-verification-and-reflection.md) | Recheck behavior, safety evidence, and the limits of your proof. |

## How to use this guide

Each chapter gives explanations, exercises, and checkpoint questions. Read the
explanation, make predictions, then discuss your reasoning with the tutor before
moving on. The Rust snippets in the conceptual chapters illustrate mechanisms
with unrelated examples; they are not solutions to the list exercise. It is
fine to ask for a different explanation whenever a prerequisite is unfamiliar.

The starter code uses `unsafe`, and the exercise asks you to investigate possible
bugs. **Do not assume that compiling, a passing test, or a passing Kani harness
means it is safe to execute every operation.** Prefer analyzing suspected
memory-safety failures with Kani first; discuss the risks with your tutor before
running a counterexample natively. Chapter 8 explains the distinction.

The supplied exercise text and starter code are by Ferrous Systems. The
repository identifies that material as licensed under
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); see the
[original exercise](https://rust-exercises.ferrous-systems.com/latest/book/advanced/kani-linked-list)
for the source. This companion does not contain a corrected implementation.
