# 10. Verification and reflection

## Recheck the whole claim

Revisit the contract from Chapter 5 and the input domains recorded for your
harnesses. Run the relevant Kani harnesses again, with safety and unwinding
checks enabled. Record the exact command, tool version, harness names, input
domains, assumptions, unwind settings, checks, and outcomes. If a harness does
not finish or a check is undetermined, record that instead of calling it a pass.

Review whether your bounded scenarios collectively include empty and nonempty
lists, different positions, in-range and out-of-range indices, and repeated
element values. Identify which operations build and inspect those lists. Passing
for lists produced by a particular construction sequence does not automatically
cover all states reachable through other sequences of list operations.

Use the ordinary Rust tools as appropriate: `cargo check` for compilation,
`cargo clippy` for common code-quality feedback, and `cargo test` or targeted
tests when the paths are appropriate to execute. The earlier safety caution
still applies: neither ordinary tests nor playback can make undefined behavior
safe. Explain what you are going to run before executing a suspect test. An
optional Miri run can add evidence for concrete paths if available, but it does
not replace the Kani proof or a manual unsafe-code review.

## Describe the limits honestly

A good conclusion is specific: “These properties passed for these constructed
states, element types, and index ranges, with these assumptions and bounds.”
It is not “the linked list is proven correct.” Consider at least:

- **Bounds:** larger lists, indices outside the chosen domain, and longer
  operation sequences may not have been modeled.
- **Specification:** a harness proves the properties it actually checks; an
  incomplete oracle or a missing observation can miss a logical defect.
- **Assumptions and reachability:** excluded cases and impossible paths cannot
  provide evidence, even when output is green.
- **Safety coverage:** Kani checks many important issues, but does not check all
  Rust undefined behavior, including all pointer aliasing violations. Tool
  versions and enabled flags matter. See Kani's
  [soundness and limitations](https://model-checking.github.io/kani/soundness.html).
- **Generics and construction:** verification with one concrete `T` or one
  way of building a list does not automatically establish correctness for all
  element types or all states permitted by a safe API.

Review remaining unsafe blocks manually against their documented contracts,
including allocation lifecycle, aliasing, and cleanup. Capture any known gaps
in the progress log rather than silently treating them as solved. Further
exploration can be optional; the goal here is the original Kani exercise, not
a production-ready general-purpose collection.

## Final reflection

Explain the path from the list's abstract contract through your harness,
observed evidence, your repair, and the final results. Then answer:

1. What does `unsafe` require you to justify that the borrow checker does not?
2. Which cases did your proof cover, and what would an overclaim look like?
3. What did a concrete counterexample or playback add to your understanding?
   If playback was unavailable, why, and what evidence did you use instead?

**Done when:** relevant checks have been run or their blockers recorded, the
learner can explain the implementation and proof in their own words, and the
progress log states the final scope and unresolved concerns.
