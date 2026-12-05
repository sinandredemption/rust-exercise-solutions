#!/usr/bin/env bash
set -euo pipefail
cd "${1:?pass extracted release tree}"
[[ $(make -s kernelversion) == 7.3.7 ]]
grep -nE 'SAMPLE_RUST_MISC_DEVICE|rust_misc_device' samples/rust/{Kconfig,Makefile}
grep -nE 'type Ptr|fn (open|ioctl|read_iter|write_iter)|kiocb\.file\(|simple_read_from_buffer|copy_from_iter_vec' samples/rust/rust_misc_device.rs
grep -nE 'type Ptr|fn (open|ioctl|read_iter|write_iter)|owner:|from_foreign|into_foreign' rust/kernel/miscdevice.rs
for helper in is_empty simple_read_from_buffer copy_from_iter; do
    grep -nE "pub fn $helper\(" rust/kernel/iov.rs
done
grep -nE 'Trixie|rustavailable|libclang|rust-src' Documentation/rust/quick-start.rst
for tool in rustc llvm bindgen; do printf '%s minimum: ' "$tool"; scripts/min-tool-version.sh "$tool"; done
