#!/usr/bin/env bash
set -euo pipefail
project=$(cd "$(dirname "$0")/.." && pwd)
source "$project/scripts/env.sh"
[[ $(. /etc/os-release; echo "$VERSION_CODENAME") == trixie ]]
[[ $LLVM == -19 ]]
[[ $(uname -m) == x86_64 ]]
cd "$KDIR"
[[ $(make -s ARCH=x86 LLVM="$LLVM" kernelversion) == 7.3.7 ]]
rustc -vV
clang-19 --version
bindgen --version
dpkg-query -W rustc rust-src bindgen clang-19 llvm-19 lld-19 libclang-19-dev
test -f "${RUST_LIB_SRC:?set path to matching Rust library sources}/core/src/lib.rs"
bash "$project/scripts/verify-source.sh" "$KDIR"
make ARCH=x86 LLVM="$LLVM" rustavailable
make ARCH=x86 LLVM="$LLVM" x86_64_defconfig
scripts/config --set-str LOCALVERSION '-rfl-lab' -d LOCALVERSION_AUTO \
 -d DEBUG_INFO -e DEBUG_INFO_NONE -d DEBUG_INFO_BTF -d MODVERSIONS -d MODULE_SIG \
 -d MODULE_FORCE_UNLOAD -d DRM -e MODULES -e MODULE_UNLOAD -e RUST \
 -e PCI -e EFI_PARTITION -e EXT4_FS -e DEVTMPFS -e DEVTMPFS_MOUNT \
 -e SERIAL_8250 -e SERIAL_8250_CONSOLE -e BINFMT_ELF -e BINFMT_SCRIPT \
 -e PROC_FS -e SYSFS -e TMPFS -e TMPFS_POSIX_ACL -e TMPFS_XATTR \
 -e VIRTIO -e VIRTIO_PCI -e VIRTIO_BLK -e VIRTIO_NET -e INET -e IPV6 \
 -e CGROUPS -e CGROUP_BPF -e BPF_SYSCALL -e FHANDLE -e SECCOMP -e SECCOMP_FILTER -e AUTOFS_FS -e INOTIFY_USER \
 -e EPOLL -e SIGNALFD -e TIMERFD -e EVENTFD -e UNIX -e PACKET
make ARCH=x86 LLVM="$LLVM" olddefconfig
make ARCH=x86 LLVM="$LLVM" prepare
for k in RUST MODULES MODULE_UNLOAD EFI_PARTITION EXT4_FS VIRTIO_PCI VIRTIO_BLK VIRTIO_NET DEVTMPFS_MOUNT SERIAL_8250_CONSOLE; do
 grep -x "CONFIG_$k=y" .config
done
[[ $(make -s ARCH=x86 LLVM="$LLVM" kernelrelease) == 7.3.7-rfl-lab ]]
make ARCH=x86 LLVM="$LLVM" -j"${JOBS:-4}"
test -s arch/x86/boot/bzImage
test -s Module.symvers
sha256sum .config arch/x86/boot/bzImage Module.symvers
