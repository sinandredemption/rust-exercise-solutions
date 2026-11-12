# 8. Failures and playback

## Read the result before reacting

Kani reports checks and locations. A failed assertion suggests that a stated
property can be violated; a pointer check can indicate an invalid memory access;
an unwinding assertion says the loop bound was insufficient for the explored
path. A compilation error, unsupported feature, timeout, or resource exhaustion
is a different kind of problem again. One failure may prevent other properties
from being determined. Ask your tutor about the **first** useful symptom, then
trace the execution rather than assuming every reported line is a separate bug.

A *counterexample* is an assignment to symbolic inputs and an execution path
that demonstrates a failed check in Kani's model. Compare its initial state and
result to your contract. Consider whether construction, the method, observation,
or cleanup is involved; the harness itself can also be wrong.

## Concrete playback

The exercise asks for playback tests if Kani finds bugs. Playback is an
experimental Kani feature, and its flags and limitations can change. In the
[current documentation](https://model-checking.github.io/kani/reference/experimental/concrete-playback.html),
you can request a generated test without modifying your source using:

```sh
cargo kani -Z concrete-playback --concrete-playback=print --harness <harness-name>
```

Replace the placeholder with your harness name; check `cargo kani --help` and
the documentation for your installed version. Print mode can expose concrete
values and test text. `inplace` instead edits source, so do not use it casually
or let the tutor do so without your explicit agreement. The documented workflow
places a generated test in the same module as the harness and uses the same Kani
version and compilation options for playback:

```sh
cargo kani playback -Z concrete-playback -- <generated-test-name>
```

This is a playback command, **not** a normal `cargo test` command. The source
placement and configuration matter because harnesses are normally gated with
`cfg(kani)`. Discuss the generated test with your tutor before preserving it or
executing it; a handwritten regression is a separate exercise for you to write.

Kani's current playback documentation says it does not generate tests for
failing non-panic checks such as undefined-behavior checks, and it has other
limitations. If no playback is generated, record the check, Kani's diagnostics,
and the reason; don't pretend a playback test exists. Other counterexample or
visualization features may be available in your installed version.

## Safety first

Playback executes a concrete test. A suspected use-after-free or other UB may
not produce a reliable assertion or crash; native execution is not a safe or
conclusive way to diagnose it. Prefer Kani's diagnostic and model-level trace
first. Discuss the risks with your tutor before executing a suspect test.
Miri, if already available or installed with your permission, can be a useful
optional interpreter for suitable concrete tests; it covers executed paths and
has its own limitations, so a clean Miri run is not an exhaustive proof either.

## Try and discuss

Select one failure, describe its check and location, and ask what the report
establishes. If supported, request playback in print mode and inspect the
generated inputs. Record the command and result. If your proof passed instead,
explain its domain and investigate a separate toy failure from Chapter 6 for
playback practice without claiming it is a list defect.

## Checkpoint

- How is an unwinding failure different from a failed behavioral assertion?
- Why might Kani report a memory-safety failure without producing a runnable
  playback test?

**Done when:** you can interpret the result and, where supported and appropriate,
generate and understand a playback case without silently modifying the project.
