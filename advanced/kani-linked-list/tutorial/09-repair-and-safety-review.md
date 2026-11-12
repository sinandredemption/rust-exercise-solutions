# 9. Repair and safety review

## From evidence to a change

Choose one investigated failure from your own harness. Before changing code,
explain the relevant contract, the observed symptom, and your hypothesis to
the tutor. Draw the list state involved if that helps. Then propose and write
your own change. Work on one issue at a time; a verification run may reveal
more after an earlier failure is addressed.

If the evidence implicates a helper rather than `remove_at`, consider how it
affects constructing, observing, or cleaning up the state under test. The
exercise asks you to fix bugs Kani discovers; fixing an implicated helper can
therefore be in scope. Discuss the evidence and keep changes focused rather
than redesigning the entire list.

## Review the safety argument

For every unsafe operation you touch, be prepared to explain why it is safe at
that point. The following questions are prompts, not a recipe for a fix:

- What allocation does each pointer refer to? Is that allocation still live,
  initialized, correctly aligned, and appropriate for the access being made?
- Who owns each node's allocation before and after the operation? Can it be
  freed exactly once, without an active owner or link later using freed memory?
- If a raw pointer is converted into a reference, what access and aliasing
  requirements apply for that reference's lifetime?
- What happens to the list's invariants when the operation returns normally,
  returns early, or unwinds? What will cleanup subsequently try to access?
- Does the reasoning still make sense for an empty list, one node, and nodes
  at different positions? Does it depend on the element type or its destructor?

Write useful `// SAFETY:` comments where you introduce or change unsafe
operations: explain the facts that make the operation valid, not merely that
the code is inside an unsafe block. Comments are explanations, not substitutes
for correct code. The tutor can review them by asking questions rather than
writing the answers.

## Verify without hiding evidence

Rerun the same harness with its original meaningful domain and checks. If it
still fails, use the result to revise your hypothesis. Once an investigated case
is understood, consider a focused regression test that you author. Before
running it or other tests natively, assess whether the path might still invoke
undefined behavior; a passing native run alone does not establish safety.

Avoid "fixes" that merely narrow away the failing input, skip cleanup, or
weaken the expected behavior. You may adjust a harness if the harness itself is
wrong, but document why and keep track of the domain and checks that changed.
Run `cargo check` and, when appropriate, `cargo clippy` for compiler and style
feedback; neither establishes pointer soundness.

## Checkpoint

- Which invariant did your change need to preserve, and how do you know it
  holds on every relevant return path?
- What evidence supports your safety argument, and what remains a manual
  obligation beyond what the tools checked?

**Done when:** you have investigated and addressed the evidenced defects within
the exercise's scope, can explain your changes, and have recorded any remaining
failures or limitations. Do not mark the work complete merely because one
counterexample disappeared.
