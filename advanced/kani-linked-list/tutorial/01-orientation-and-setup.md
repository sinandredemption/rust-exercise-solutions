# 1. Orientation and setup

## The destination

The upstream exercise gives you an existing, intentionally limited doubly
linked list. It asks you to use Kani to investigate whether `remove_at` behaves
correctly, generate playback tests if possible when Kani finds bugs, and fix
the problems you discover. You will build a proof harness and repair supplied
code; you do not need to invent the data structure from scratch.

A *proof harness* is a small Rust function that sets up the situation to
verify, invokes the code under examination, and states properties to check.
You will learn how to write one later. For now, the goal is a project that
contains the **unchanged** upstream starter and a working Kani installation.

## Create the library

From this directory (`advanced/kani-linked-list/`), create a Cargo library:

```sh
cargo init --lib --name kani-linked-list .
```

If a Cargo project already exists, inspect it with your tutor before running
this command or overwriting anything. A library crate exposes code for other
Rust code to use; unlike an executable, it does not need a `main` function.
Cargo normally puts the library in `src/lib.rs` and its package settings in
`Cargo.toml`.

Open the [original exercise](https://rust-exercises.ferrous-systems.com/latest/book/advanced/kani-linked-list)
and copy its **Starting code** into `src/lib.rs`, replacing Cargo's default
sample. The web page's Rust playground may show or hide wrapper lines such as
`fn main() { ... }`: use the library items from the exercise, not a playground
`main` wrapper. Keep the starter as supplied, including its tests and the empty
proof area. Do not repair or implement anything yet.

Run `cargo check` to check that the library compiles. `cargo test --no-run` can
also compile tests without running their test functions. Warnings are not
necessarily defects in your setup; discuss them with the tutor. Because the
starter contains unsafe code to investigate, defer executing tests involving
unreviewed behavior until you and the tutor have discussed the risk.

## Install and check Kani

Kani is a separate tool from Rust's compiler. First check whether `cargo kani
--version` works. If not, consult the official [installation guide](https://model-checking.github.io/kani/install-guide.html).
At the time this guide was written, the documented installation was:

```sh
cargo install --locked kani-verifier
cargo kani setup
cargo kani --version
```

These commands download software and install it in your user environment;
read the guide and decide before running them or asking the tutor to do so.
The upstream exercise shows configuration using Kani 0.56.0; Kani evolves, so
use the documentation for your installed version and record that version in
the progress log. Do not mix version-specific setup or playback instructions
without checking compatibility.

Kani injects its own `kani` crate when it verifies a package, so an ordinary
Cargo dependency is not required just to use a `#[cfg(kani)]` proof module.
The exercise's editor-completion settings and optional nightly toolchain are
separate conveniences, not prerequisites to learning the exercise. See the
[Kani usage guide](https://model-checking.github.io/kani/usage.html) if editor
diagnostics need attention; do not change your toolchain solely to silence an
editor before discussing it.

## Try and discuss

1. In your own words, what work has the exercise already supplied, and what
   work remains for you?
2. Locate `DoublyLinkedList`, `remove_at`, the unit test, and the proof module
   in the starter. You do not need to understand their bodies yet.
3. Tell the tutor what `cargo check` and the Kani version command reported.
   A missing tool or download problem is a setup blocker, not a failed proof.

## Checkpoint

- Why does `cargo check` succeeding tell you less than whether an unsafe
  operation is correct?
- What parts of the work will you write yourself, and what was supplied?

**Done when:** the starter is in place unchanged, the library compiles, Kani's
version is recorded, and you can explain the broad task. If installation is
blocked, record the blocker and discuss whether to continue reading first.
