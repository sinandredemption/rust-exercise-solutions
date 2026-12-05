# Optional exercise: bounded per-open read/write

Start after Task 10 passes. The same `/dev/rfl-lab` node and HELLO ioctl remain; this version also transfers real bytes using `read`, `write`, `readv` and `writev` on one `O_RDWR` file descriptor. Build **[`stages/advanced.rs`](stages/advanced.rs)** with the supplied Kbuild, not a patch on top of the upstream sample.

## Design and ownership

The reported 7.3.7 `MiscDevice` iterator callbacks receive `Kiocb<'_, Self::Ptr>` and a mutable destination/source iterator. The tagged sample uses pinned per-open state, a mutex, `simple_read_from_buffer`, and `copy_from_iter_vec`. This implementation keeps the pinned per-open mutex and read helper, but writes through bounded `copy_from_iter(&mut [u8])` rather than growing a vector. Check its signature/count semantics in exact-release `rust/kernel/iov.rs`. `rust/kernel/fs/file.rs` and `rust/kernel/miscdevice.rs` are the anchors for retrieving the borrowed session and releasing its owned pointer. The exact callback contract comes from the user-recovered archive, not moving Rustdoc.

A **256-byte snapshot** and its logical cursor are protected by one sleeping mutex. The cursor lives in the same lock as the bytes so duplicate descriptors cannot race separate VFS position snapshots in the lab's ordinary sequential interface. Unlike the upstream sample, this exercise does not use the VFS offset as the authoritative cursor. Do not use `lseek`, `pread`, `pwrite`, append semantics, mmap, or poll against it; positional I/O behavior is outside the lab contract. `O_NONBLOCK` and `RWF_NOWAIT` are also outside this exercise: the callbacks may sleep while taking the mutex or faulting in user memory. Separate `open()` calls allocate separate sessions. `dup()` shares one. This is not a shared mailbox: `echo > /dev/rfl-lab` followed by a separate `cat` does not round-trip data.

The mutex is held during bounded copies in sleepable process context. That can delay a simultaneous operation on a duplicate fd if memory faults, but avoids torn snapshots and racy cursor updates. There is no spinlock, retained userspace pointer, or handwritten `unsafe`. Write first copies to initialized scratch bytes; only actual progress is committed. Read sends only the initialized prefix and commits the position only on a positive count. A concurrent writer replaces data atomically from the perspective of another callback, but sequences of multiple syscalls are not transactions. Allocation is bounded per open, not globally across all opens.

## Data contract and exact checks

| Probe in [`tests/client.c`](tests/client.c) | Expected |
|---|---|
| Fresh open, HELLO and invalid request | Empty (`read` → `0`), HELLO → `0`, unknown ioctl → `-1/ENOTTY`. |
| Binary write / short read / dup / independent open | Write `41 00 ff 42` → `4`; independent open → EOF; original reads `41 00`, duplicate reads `ff 42`, next read → `0`. |
| Zero-length I/O | Returns `0` with no change to contents or cursor. |
| Oversized write | Write 300 → 256, then read 300 → 256 with exact prefix equality, then EOF. Retrying the unwritten suffix is another replacement, not append. |
| Valid vectors | Write `ab` + `cd` → 4, read into `1` + `3` bytes → `abcd`, then EOF. |
| Zero-progress user copy fault / EOF | `PROT_NONE` read/write with requested progress → `-1/EFAULT`; after writing `keep` and reading `k`, the next valid read returns exactly `eep`. At EOF, a `PROT_NONE` destination still returns `0` without touching user memory. |
| Fault after progress | `writev` copies `XY` then faults → `2`, snapshot is only `XY`; reading `XYZ` into a one-byte good vector followed by a bad vector → `1` (`X`), next read returns `YZ`. |
| Reopen | Closing a session containing `discard` frees it; a new open reads `0`. |
| Lifetime | Normal unload refused with live fd, then succeeds after close; module, node and misc sysfs entry disappear. |

Every successful nonzero write rewinds the cursor, including a short write due to a fault after progress. At EOF another successful write makes new bytes readable. If the tagged copy helper produces different fault/partial semantics, preserve the failing log and inspect that helper; do not mark the expected observations as passes.

## Build, run and restore

Inside the Debian guest, with the full Task 6 tree available:

```bash
cd ~/rfl-project
bash scripts/stage.sh advanced         # stock or lab kernel is fine for compile
# Run the remaining commands only after booting 7.3.7-rfl-lab in QEMU.
bash scripts/test-stage.sh advanced
cp logs/advanced-guest.log logs/advanced-first-guest.log
bash scripts/test-stage.sh advanced    # reload after cleanup
```

Expect `PASS: advanced cleanup` and the contract rows above. The runner checks loaded kernel release, matching vermagic release token, module file hash, dynamic device registration, busy unload and final cleanup. The C fixture is compiled with warnings as errors in the guest. Inspect `logs/advanced-dmesg.log` for kernel warnings or oopses. If a run is interrupted, close userspace descriptors before `bash scripts/reset-module.sh`. To return to the central target, `bash scripts/test-stage.sh 10` uses its independent output directory.

Run and record these checks for your own implementation; reference results do not validate it.
