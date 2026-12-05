#!/usr/bin/env bash
# Run on WSL. Do not open this disk concurrently in a second QEMU.
set -euo pipefail
mode=${1:?stock or lab}
disk=$(realpath -e -- "${2:?path to working qcow2}")
[[ $disk != *,* && -r /dev/kvm && -w /dev/kvm ]]
case "$mode" in
 stock)
    if [[ ${STOCK_DISPLAY:-gtk} == serial ]]; then boot=(-nographic)
    else boot=(-display "${STOCK_DISPLAY:-gtk}"); fi
    if [[ -n ${OVMF_CODE:-} || -n ${OVMF_VARS:-} ]]; then
        test -r "${OVMF_CODE:?set the non-Secure-Boot OVMF code path}"
        test -w "${OVMF_VARS:?set a private copy of matching OVMF vars}"
        boot+=(-drive "if=pflash,format=raw,readonly=on,file=$OVMF_CODE"
               -drive "if=pflash,format=raw,file=$OVMF_VARS")
    fi;;
 lab)
    kernel=$(realpath -e -- "${3:?path to copied bzImage}")
    uuid=$(cat "${4:?path to root.partuuid file}")
    [[ $uuid =~ ^[[:xdigit:]]+(-[[:xdigit:]]+)+$ ]]
    boot=(-nographic -kernel "$kernel" -append "root=PARTUUID=$uuid rootfstype=ext4 rootwait rw console=ttyS0");;
 *) exit 2;;
esac
exec qemu-system-x86_64 -machine q35 -accel kvm -cpu host -m "${VM_RAM:-6G}" -smp "${VM_CPUS:-4}" \
 -drive "if=virtio,format=qcow2,file=$disk" \
 -netdev "user,id=labnet,hostfwd=tcp:127.0.0.1:${SSH_PORT:-2222}-:22" \
 -device virtio-net-pci,netdev=labnet "${boot[@]}" -no-reboot
