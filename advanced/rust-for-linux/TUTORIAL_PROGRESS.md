# Tutorial progress

## Tasks

| Task | Goal | Status | Highest hint | Notes |
|---|---|---|---|---|
| 1–5 | Original environment and setup | skipped | — | Prior VM validation is separate from the learner's work. |
| 6 | Build and boot the lab kernel | done | — | |
| 7 | Smoke-test a Rust module | done | 4 | Learner implemented, built, loaded and unloaded their module; log messages observed. Module description warning intentionally deferred. |
| 8 | Register a misc device | not started | — | |
| 9 | Open and close | not started | — | |
| 10 | ioctl and userspace client | not started | — | |
| Optional | Bounded per-open read/write | not started | — | Separate advanced exercise. |

Status: `not started`, `in progress`, `blocked`, `done`, or `skipped`.

## Current focus

- Current focus: Task 7 complete; ask before beginning Task 8.
- Learner implementation: not started.
- Background: comfortable with Rust; has written basic Linux device drivers in C. Preferred approach: reuse the prepared VM and skip Tasks 1–5.

## Concept log

- None yet.

## Session history

- 2026-12-02: Created the guided-learning workspace and project-specific tutor instructions. Prior reference validation is not learner implementation evidence.

- 2026-12-02: Learner chose to start with setup.
- 2026-12-02: Host checks: x86_64, QEMU 10.2.1, KVM accessible, 812 GiB free on WSL filesystem.
- 2026-12-02: Existing working disk, checkpoint, lab kernel and SSH artifacts found; no QEMU process running. Guest contents and toolchain still need verification.
- 2026-12-03: Learner requested a self-contained Git workspace; copied the supplied tutorial and reference materials into `reference/` without copying the VM or machine-specific logs. Discussed built-in root disk and filesystem support for direct boot without an initramfs.
- 2026-12-03: Identified CONFIG_RUST. Learner requested that historical validation and other process artifacts stay out of Git.
- 2026-12-03: Booted the existing working guest on stock Debian kernel 6.12.118+deb13-amd64; root has 27 GiB free. Linux 7.3.7 source is present and `make ARCH=x86 LLVM=-19 rustavailable` reports Rust available. Guest left running.
- 2026-12-03: Learner configured and saved the kernel in menuconfig. Tutor-started build was stopped at learner request; learner prefers to run builds personally. Partial build outputs remain and make can resume.
- 2026-12-04: Learner built the configured kernel, verified artifact hashes and root PARTUUID, then directly booted it. Guest reported 7.3.7-rfl-lab and the expected ext4 root and serial-console arguments.
- 2026-12-05: Learner implemented Task 7, compiled with external Kbuild, confirmed vermagic matches the running lab kernel, and observed init and Drop messages after normal load and unload. Discussed module state lifetime. A missing-description modpost warning was intentionally left unresolved.
