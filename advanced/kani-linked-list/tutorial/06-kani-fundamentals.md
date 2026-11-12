# 6. Kani fundamentals

## Tests and verification

An ordinary test runs the program for concrete inputs you chose. A property
test typically samples many generated inputs. Kani is a *bounded model checker*:
it analyzes a harness and searches the modeled executions for a counterexample
to the checks. Symbolic values let it reason over a domain rather than running
each concrete value one at a time.

A successful run means the checked properties hold for the modeled executions
under that harness's assumptions and bounds, subject to Kani's capabilities.
It is not a blanket claim that the program is correct for every input or that
all kinds of undefined behavior are ruled out. A failing check gives evidence
to investigate; a timeout, unsupported operation, compilation error, or failed
unwinding check is not a successful proof.

## A small unrelated harness

This example checks arithmetic, not the linked list. Read it first, then, if
you want to try it, put it in a separate file such as `kani-basics.rs`, not in
the list implementation:

```rust
#[kani::proof]
fn main() {
    let number: u8 = kani::any();
    kani::assume(number < 10);
    let next = number + 1;
    assert!(next > number);
}
```

Run the standalone example with `kani kani-basics.rs` after installing Kani.
The `#[kani::proof]` attribute marks the function as a harness. `kani::any()`
represents any valid `u8` value; the type annotation tells Kani which kind of
value. `kani::assume` restricts the executions considered after it: this
example considers values from 0 through 9. `assert!` states a property Kani
must check. Kani also inserts checks for issues such as arithmetic overflow and
many invalid pointer accesses; the exact set depends on its version and flags.

Try predicting what happens if the assumption is removed, then run the toy
example and interpret the result with your tutor. Do not disable overflow
checks just to make it pass. Restore or keep the toy example separately from
your exercise work.

## Assumptions are not assertions

An assertion asks Kani to verify a claim. An assumption removes executions
that do not satisfy it. If assumptions accidentally exclude all inputs, a
property can appear to pass without checking any meaningful case: this is a
*vacuous* result. Always explain why a constraint is justified, and check that
important cases can actually reach the operation. Kani's coverage facilities
can help investigate reachability; consult your version's documentation.
`kani::any_where` is a convenient way to request a constrained symbolic value;
it still narrows the domain and must be justified.

## Loops and unwinding

To analyze a loop, Kani expands or *unwinds* its iterations. If automatic
unwinding is impractical, `#[kani::unwind(N)]` or a command-line bound can set
a limit. Too small a limit causes an unwinding assertion failure: Kani has not
established the other results for all relevant executions. Keep unwinding
checks enabled; make the input domain manageable and adjust the bound until
the checks pass. Include loops in helpers, traversal, and cleanup when thinking
about the bound. The appropriate number is not necessarily the list length.

Read the official [first steps](https://model-checking.github.io/kani/tutorial-first-steps.html),
[loop unwinding](https://model-checking.github.io/kani/tutorial-loop-unwinding.html),
and [usage](https://model-checking.github.io/kani/usage.html) pages as needed.

## Checkpoint

- How do `assume` and `assert` play different roles in a harness?
- What does an unwinding assertion failure mean, and why is suppressing it not
  a proof that a loop is correct?

**Done when:** you can explain the toy harness's domain and interpret the
difference between a successful check, a counterexample, and an incomplete run.
