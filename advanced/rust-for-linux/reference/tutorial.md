# Build a Rust Linux misc-device driver

Your Debian 13 `nocloud` disk is already enlarged to 35 GiB. Finish its first boot, build in that guest under its stock kernel, then have QEMU boot the same disk with the kernel you just built. This keeps toolchain and module artifacts together and leaves both the stock guest boot and the Ubuntu WSL2 kernel untouched.

**Baseline, 2026-12-01:** Linux **7.3.7**, stable release dated **2026-11-30**. **7.4-rc5**, dated **2026-11-29**, is the separate mainline release candidate. Sources: [updated kernel.org release table](https://cdn.kernel.org/) and [stable maintainer announcement](https://lwn.net/Articles/1110573/). The reference implementation was tested in a Debian guest; validate your own implementation independently.

```mermaid
flowchart LR
    W[WSL2: QEMU with KVM] --> G[Debian 13 stock boot: build kernel and module stages]
    G -->|copy bzImage and root PARTUUID to WSL| L[QEMU direct boot: 7.3.7-rfl-lab]
    L --> T[Run C client and unload tests in guest]
```

## Stage the original setup tasks

| Original [Ferrous Systems task](https://rust-exercises.ferrous-systems.com/latest/book/advanced/building-linux-kernel-driver) | Prerequisites and action                                                                                                                                | Completion check                                                                               |
| ----------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| **Task 1: “Fetch a Debian disk image”**                                                                                       | Official Debian 13 `nocloud` amd64 image (already staged). Preserve the base. Start on the WSL Linux filesystem with QEMU and KVM.                      | QEMU identifies the working disk as qcow2; `uname -m` on WSL is `x86_64`.                      |
| **Task 1a: “Fetch the BIOS (AArch64 only)”**                                                                                  | Not needed on amd64. Start with x86 QEMU firmware; use non-Secure-Boot OVMF only if the existing image needs UEFI.                                      | Stock boot menu appears.                                                                       |
| **Task 2: “Resize the disk image”**                                                                                           | Already enlarged to 35 GiB; do not resize again. With QEMU stopped, save a checkpoint.                                                                  | `qemu-img info` shows 35 GiB virtual capacity; distinct base and checkpoint exist.             |
| **Task 3: “Boot it up”**                                                                                                      | Configure guest in its visible console before expecting SSH. Use loopback forwarding, a dedicated key, and a non-root login.                            | Firstboot completes; separate SSH session and `sudo` work.                                     |
| **Task 4: “Resize the partition”**                                                                                            | Disk capacity is not filesystem capacity. Identify the guest’s actual ext4 root partition and inspect space before optional `growpart` and `resize2fs`. | `findmnt`, `lsblk`, and `df` agree; at least 18 GiB free for the lab build; PARTUUID captured. |
| **Task 5: “Pre-requisites”**                                                                                                  | Install build packages and matching Rust source, LLVM and bindgen in Debian.                                                                            | Exact package versions logged; extracted release’s `rustavailable` succeeds.                   |

## Bring up the stock guest

**WSL Bash:** Use this tracked `reference/` directory as the lab package (`~/rfl-lab` below is a placeholder for its actual path). Set `DISK` to the *actual* working qcow2 path. Do not use the official base file as the writable disk. Close any other QEMU process using it. Keep logs, disk and firmware files on the WSL Linux filesystem. The script defaults to KVM, four vCPUs, 6 GiB guest RAM, and loopback SSH port 2222 on your 16 GiB host. Check WSL has enough RAM available before launch.

```bash
cd ~/personal/rust-exercise-solutions/advanced/rust-for-linux/reference
export DISK="$HOME/vms/debian13-working.qcow2"  # change to actual working copy
qemu-system-x86_64 --version
uname -m; free -h; df -h "$HOME"
test -r /dev/kvm && test -w /dev/kvm
qemu-img info --backing-chain "$DISK"
bash vm/reset.sh "$DISK" "$HOME/debian13-before-firstboot.qcow2"
mkdir -p vm-artifacts
ssh-keygen -t ed25519 -f "$PWD/vm-artifacts/labkey" -N '' -C debian-rfl-only
cat vm-artifacts/labkey.pub
bash vm/boot.sh stock "$DISK"
```

Firstboot needs an interactive display. Under WSLg, use the default GTK window (on Ubuntu, install `qemu-system-gui` if your QEMU build needs that display module). If the guest has a blank display after GRUB, press `e` in its stock boot entry, remove `quiet` if present, and append `console=tty0` **last** on the `linux` line; boot that edit with `Ctrl+X`. Complete the locale/timezone/hostname prompts if shown and set a strong local root password if prompted. If console root is initially passwordless, set it with `passwd` after logging in. If only serial is available, use `STOCK_DISPLAY=serial` with a stock boot entry already configured for serial; switch back to the visible console if firstboot is not presented. Do not assume cloud-init or inject a NoCloud seed merely because the filename contains `nocloud`. See [Debian cloud image project](https://salsa.debian.org/cloud-team/debian-cloud-images) and [Debian firstboot documentation](https://manpages.debian.org/trixie/systemd/systemd-firstboot.1.en.html).

If no boot menu appears and the disk requires UEFI, install/use OVMF on WSL; copy the matching writable vars template to this VM’s artifact directory. Set `OVMF_CODE` and `OVMF_VARS` explicitly to the non-Secure-Boot firmware and the private vars copy, then re-run `vm/boot.sh stock`. Do not share vars between guests. If GTK is unavailable but the display is necessary, `STOCK_DISPLAY=vnc=127.0.0.1:7` selects a loopback VNC display (TCP 5907); connect from a local VNC viewer only. Shut down before changing the firmware or display command.

**Guest stock console, as root:**

```bash
cat /etc/os-release; uname -r; uname -m
ip -br addr; ip route
apt update
apt install -y sudo openssh-server ca-certificates curl xz-utils gnupg \
  cloud-guest-utils e2fsprogs fdisk unzip kmod build-essential bc bison flex \
  libelf-dev libssl-dev pkg-config python3 cpio gawk \
  rustc rust-src bindgen rustfmt rust-clippy clang-19 llvm-19 lld-19 libclang-19-dev
adduser lab
usermod -aG sudo lab
install -d -m 0700 -o lab -g lab /home/lab/.ssh
cat >/home/lab/.ssh/authorized_keys  # paste the one public-key line, then Ctrl+D
chown lab:lab /home/lab/.ssh/authorized_keys
chmod 0600 /home/lab/.ssh/authorized_keys
install -d /etc/ssh/sshd_config.d
printf '%s\n' 'PermitRootLogin no' 'PasswordAuthentication no' \
  'KbdInteractiveAuthentication no' >/etc/ssh/sshd_config.d/00-rfl-lab.conf
sshd -t && systemctl enable --now ssh && systemctl restart ssh
sshd -T | grep -E '^(permitrootlogin|passwordauthentication|kbdinteractiveauthentication) '
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

If `apt update` fails because the guest has no IPv4 lease, identify the virtio interface with `ip -br link`. Inspect `systemctl status systemd-networkd networking` and the existing DHCP configuration. On a guest using `systemd-networkd`, with no other manager controlling that interface, create `/etc/systemd/network/10-rfl.network` with `[Match]`, `Name=<observed interface>`, `[Network]`, `DHCP=yes` on separate lines; enable/start `systemd-networkd` and verify address, default route and DNS before retrying. Do not assume an interface name. The QEMU user NAT is not bridged to your LAN.

If the guest has an address and route but outbound package downloads are permitted only through the WSL host’s HTTPS proxy, verify the approved proxy endpoint on the host and use it via the QEMU gateway. In this WSL setup, `http://10.0.2.2:9000` reaches the host proxy at `localhost:9000`; for example, add `-o Acquire::https::Proxy="http://10.0.2.2:9000/"` to `apt-get`. If the proxy inspects TLS, install the organization-approved root CA in `/usr/local/share/ca-certificates/` and run `update-ca-certificates`. Verify its fingerprint from an authorized source; never disable TLS verification or put private proxy credentials or CA material in the tutorial.

**WSL, second terminal** (cwd `~/rfl-lab`):

```bash
ssh -i vm-artifacts/labkey -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$PWD/vm-artifacts/known_hosts" -p 2222 lab@127.0.0.1
```

Match the first SSH fingerprint to the guest console. Verify `sudo -v` and keep the console open until access works. The lab user’s password is for local sudo; SSH uses the key only.

## Grow the guest root only if needed

**Guest as `lab`:**

```bash
findmnt -no SOURCE,FSTYPE /
lsblk -o NAME,TYPE,SIZE,FSTYPE,PARTUUID,MOUNTPOINTS
df -h /
```

If root already has at least 18 GiB free, skip growth. Otherwise proceed only if the root is ext4 on a verified partition of the disposable `/dev/vda` disk. The checkpoint from Task 2 is required. Check space following the actual root with `sudo sfdisk --list-free /dev/vda`. When a dry run reports that it can grow the identified partition, use:

```bash
# Guest only; stop if any check fails. No guessed partition number.
set -euo pipefail
rootdev=$(findmnt -no SOURCE /)
[[ $(findmnt -no FSTYPE /) == ext4 && $rootdev =~ ^/dev/vda([0-9]+)$ ]]
part=${BASH_REMATCH[1]}
sudo growpart -N /dev/vda "$part"
sudo growpart /dev/vda "$part"
lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS /dev/vda
# If the kernel did not pick up the new partition size, reboot STOCK and re-check first.
sudo resize2fs "$rootdev"
df -h /
```

If there is no contiguous space, the dry run fails, or root is on LVM or a different disk, stop rather than delete/move other partitions. Use a different disposable guest layout or move the build to an external filesystem. Rebooting after a partition change is not itself filesystem growth.

## Pin the release and check the toolchain

Authority for APIs: the exact archive’s `samples/rust/rust_misc_device.rs`, `rust/kernel/{miscdevice,iov,uaccess}.rs`, `rust/kernel/fs/file.rs`, and `samples/rust/{Kconfig,Makefile}`. The extracted release-source excerpt confirms `MiscDevice::Ptr`, the iterator callbacks, the `ForeignOwnable::Borrowed` ioctl argument, and pinned per-open state with a `Mutex`. We use those interfaces, not the different associated type in moving `next`. In the release tree, open the cited files or run `scripts/verify-source.sh` for numbered anchors. Review the helper bodies too; the script prints anchors, not proof of types or fault behavior.

The exact archive’s `Documentation/rust/quick-start.rst`, `Documentation/process/changes.rst`, `scripts/min-tool-version.sh`, and `scripts/rust_is_available.sh` are the build authorities. The extracted 7.3 Quick Start documents Debian Trixie packages and recommends the `rustavailable` preflight; the [published 7.3 requirements](https://docs.kernel.org/7.3/process/changes.html) list Rust **1.85.0**, LLVM **17.0.1**, bindgen **0.71.1** as minimums. Debian’s published Trixie packages include [Rust 1.85.1](https://packages.debian.org/trixie/rustc), [Clang 19.1.7](https://packages.debian.org/trixie/clang-19), and [bindgen 0.71.1](https://packages.debian.org/trixie/bindgen). The script selects the Debian LLVM **19** family with `LLVM=-19` and records actual installed versions. Package availability and documented minimums are not a successful compatibility test. Do not substitute an unverified compiler set if `rustavailable` fails; confirm the exact-tag scripts and minimums in the guest.

**WSL:** Create a temporary archive of the tracked reference directory and copy it to the guest. In a Bash shell from that directory:

```bash
opts=(-i "$PWD/vm-artifacts/labkey" -o IdentitiesOnly=yes -o "UserKnownHostsFile=$PWD/vm-artifacts/known_hosts")
mkdir -p "$HOME/tmp"
tar -czf "$HOME/tmp/rfl-reference.tar.gz" -C "$PWD" .
scp "${opts[@]}" -P 2222 "$HOME/tmp/rfl-reference.tar.gz" lab@127.0.0.1:
ssh "${opts[@]}" -p 2222 lab@127.0.0.1
```

**Guest as `lab`:** Reuse the already obtained tarball by copying it into `~/rfl-work`, or fetch it there. The SHA-256 below was computed from the archive downloaded in this session; it is a corruption check, not an independent publisher signature. Check kernel.org’s detached release signature against an independently trusted signer using the [kernel.org signing guide](https://www.kernel.org/category/signatures.html) before extraction. Do not proceed on a digest mismatch or an unexpected signer.

```bash
set -euo pipefail
mkdir -p ~/rfl-work ~/rfl-project
tar -xzf ~/rfl-reference.tar.gz -C ~/rfl-project
cd ~/rfl-work
base=https://cdn.kernel.org/pub/linux/kernel/v7.x
[[ -f linux-7.3.7.tar.xz ]] || curl -fLO "$base/linux-7.3.7.tar.xz"
curl -fLO "$base/linux-7.3.7.tar.sign"
printf '%s  %s\n' c4cbb90c12f90d59e49320b9ab0b5e7b7de0c15dd56ede5bc0c81ba16b30e59d linux-7.3.7.tar.xz | sha256sum -c -
xz -t linux-7.3.7.tar.xz
xz -dc linux-7.3.7.tar.xz | gpg --verify linux-7.3.7.tar.sign -
# Confirm signer fingerprint before proceeding. Extract into a fresh tree.
test ! -e linux-7.3.7
tar -xJf linux-7.3.7.tar.xz
cd ~/rfl-project
bash scripts/verify-source.sh ~/rfl-work/linux-7.3.7
```

## Task 6: Build the lab kernel

**Still in the stock Debian guest:**

```bash
set -euo pipefail
cd ~/rfl-project
mkdir -p logs
JOBS=4 bash scripts/build-kernel.sh 2>&1 | tee logs/kernel-build.log
rootdev=$(findmnt -no SOURCE /)
test "$(findmnt -no FSTYPE /)" = ext4
sudo blkid -s PARTUUID -o value "$rootdev" | tee ~/rfl-work/root.partuuid
test -s ~/rfl-work/root.partuuid
```

[`build-kernel.sh`](scripts/build-kernel.sh) runs the release’s `rustavailable` check before setting `CONFIG_RUST=y`. It checks built-in virtio PCI/disk/network, GPT, ext4, devtmpfs and serial console for direct boot. Module signing and forced unload are disabled only for this disposable lab kernel. Expected artifacts: `arch/x86/boot/bzImage` and `Module.symvers` from a full build; expected release `7.3.7-rfl-lab`. No `modules_install` or guest GRUB modification. If low on RAM, retry with `JOBS=2`. If source discovery fails, locate `core/src/lib.rs` with `dpkg -L rust-src`; export `RUST_LIB_SRC` as the library directory matching your actual `rustc -vV`. For libclang/version failures, inspect the first diagnostic and exact-tag requirements. Do not bypass the preflight.

## Tasks 7–10: Build and test one boundary at a time

The complete sources are in `stages/`; the central reference is [`module/rfl_lab.rs`](module/rfl_lab.rs). [`module/Kbuild`](module/Kbuild) declares `obj-m := rfl_lab.o`. The Makefile invokes the same Kbuild tree and LLVM selection used for the kernel. Per-stage build directories prevent stale modules from aliasing each other. The stock kernel can compile the modules; only the lab kernel can load them. See [upstream external Kbuild](https://docs.kernel.org/kbuild/modules.html) and [Rust for Linux out-of-tree API policy](https://rust-for-linux.com/out-of-tree-modules).

| Task | Edit to study | Expected evidence |
|---|---|---|
| **7: Build a kernel module** | [`task07.rs`](stages/task07.rs): `Module::init` and `Drop`, no device. | Smoke init and exit log; no `/dev/rfl-lab`. |
| **8: Create a device** | [`task08.rs`](stages/task08.rs): pin `MiscDeviceRegistration<Session>` inside `InPlaceModule`; use a deliberate `ENOTTY` open stub. | `/dev/rfl-lab` is a char node, misc major 10, dynamic minor. `PASS: open -> ENOTTY`. |
| **9: Implement open** | [`task09.rs`](stages/task09.rs): allocate an owned `Pin<KBox<Session>>` per open, as in the supplied tagged sample pattern. | `PASS: open/close`; driver `open` log. No read performed by the probe. |
| **10: Implement ioctl** | [`task10.rs`](stages/task10.rs): match the full `_IO('|', 0x80)` request word. No payload or user pointer; return `0` on success and `ENOTTY` otherwise. | `PASS: HELLO -> 0; unknown ioctl -> ENOTTY`; driver `hello` log; busy unload followed by successful normal cleanup. |

Registration is pinned because the C misc core keeps its address. The wrapper takes ownership of the returned session via file private data; callbacks borrow it, and the final file release drops it. No device reference is stored merely for logging. The module owner is expected to keep callbacks live across open files; the runner tests this by holding an fd open and requiring normal removal to fail. The same runner closes it, removes the module, and checks the node and sysfs entries vanish. Pinning is not synchronization. HELLO is a native x86-64 exercise request, not a globally assigned ioctl type or a compat ABI.

**Guest, still stock:**

```bash
cd ~/rfl-project
for stage in 07 08 09 10; do bash scripts/stage.sh "$stage" || break; done
```

Check all four `out/<stage>/SHA256SUMS` exist. A build failure stops that stage and leaves no old loadable `.ko` in its output path. Build the advanced variant only if desired; see [advanced exercise](advanced-read-write.md).

**WSL, in the shell with `opts` and with `DISK` set:**

```bash
scp "${opts[@]}" -P 2222 lab@127.0.0.1:rfl-work/linux-7.3.7/arch/x86/boot/bzImage vm-artifacts/
scp "${opts[@]}" -P 2222 lab@127.0.0.1:rfl-work/root.partuuid vm-artifacts/
sha256sum vm-artifacts/bzImage  # compare to guest logs/kernel-build.log
ssh -t "${opts[@]}" -p 2222 lab@127.0.0.1 'sudo poweroff'
# After QEMU exits, snapshot the fully prepared stock disk if space permits:
bash vm/reset.sh "$DISK" "$HOME/debian13-lab-ready.qcow2"
bash vm/boot.sh lab "$DISK" vm-artifacts/bzImage vm-artifacts/root.partuuid
```

`vm/boot.sh lab` uses QEMU’s [direct Linux boot](https://www.qemu.org/docs/master/system/linuxboot.html) and a built-in driver path to ext4 root, no initramfs. Check the serial console first if SSH fails. `VFS: Unable to mount root` or indefinite `rootwait` means check PARTUUID and built-in storage/filesystem; a login prompt with no SSH means inspect guest IP, route, and `systemctl status ssh`. If needed, power off and relaunch `stock` to fix the guest or rebuild the kernel. Use a separate WSL terminal for SSH as before.

**Guest, now lab:**

```bash
uname -r                 # must be 7.3.7-rfl-lab
findmnt /
cd ~/rfl-project
for stage in 07 08 09 10; do bash scripts/test-stage.sh "$stage" || break; done
grep -nE 'BUG:|Oops:|WARNING:|Kernel panic' logs/10-dmesg.log || true
```

Each stage must end with `PASS: <mode> cleanup`. Review full logs rather than treating the final line as sufficient. An out-of-tree module taint is expected; a new warning, oops or panic is not. Do not force-load or force-unload. For failure report, keep the first compiler error or kernel diagnostic and relevant `logs/` files.

## Compare with the lesson and reset

- Original Tasks 1–5 keep image, firmware, capacity, boot, root partition, and tool prerequisites separate. Replace passwordless Telnet with console-first/key-only SSH and replace interactive guessed partition edits with inspected growth. Reuse your Debian disk instead of fetching another image.
- Original Tasks 6–10 keep kernel → module → device → open → ioctl. Replace Linux 6.14, the legacy template clone and demo vector with exact stable-source references and self-contained stage files. Probe open directly instead of `cat`; use zero for ioctl success and a libc C client without extra dependencies. The [ioctl guidance](https://docs.kernel.org/driver-api/ioctl.html) describes the zero/`ENOTTY` convention.
- The tagged sample uses pinned per-open state, a mutex, a growable vector, and multiple ioctl commands. Central keeps only no-payload HELLO. Optional read/write uses the same iterator and ownership pattern but caps memory and puts its cursor under the same lock as the buffer. No mailing-list patch or payload ioctl is needed.
- **Module reset:** Close all descriptors and run `bash scripts/reset-module.sh` in the lab guest, then test Task 10 again if desired. The reset refuses to force removal.
- **Kernel reset:** Return to stock boot. Preserve logs and rename `~/rfl-work/linux-7.3.7`, then extract a clean authenticated tree and rebuild. Rebuild all `.ko` files from that tree, recopy `bzImage`, and verify the hash before booting. Do not reuse old stage outputs against a new build sharing the same release string.
- **VM reset:** Shut down; in WSL, `bash vm/reset.sh "$HOME/debian13-lab-ready.qcow2" "$HOME/debian13-clean-working.qcow2"`. Point `DISK` to the new path. To reset firstboot instead, use the earlier checkpoint, re-enrol the key and verify the new host fingerprint. Never delete another guest’s known-host entry. Nothing has been written to Windows.

Record your actual results in your local progress log. Lesson structure adapted from Ferrous Systems’ *Rust Exercises*, prose under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/); supplied Rust module files are GPL-2.0 per their headers.
