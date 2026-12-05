#!/usr/bin/env bash
# Use this only with QEMU stopped; always write to a new path.
set -euo pipefail
src=$(realpath -e -- "${1:?pass powered-off qcow2 checkpoint}")
dst=${2:?pass a new working qcow2 path}
test -f "$src"
[[ ! -e $dst && ! -L $dst ]]
for proc in /proc/[0-9]*; do
    [[ -e $proc/exe ]] || continue
    exe=$(basename "$(readlink -f "$proc/exe" 2>/dev/null || true)")
    [[ $exe == qemu-system-x86_64 ]] || continue
    args=$(tr '\0' ' ' <"$proc/cmdline" 2>/dev/null || true)
    if [[ $args == *"$src"* ]]; then
        printf 'Refusing to checkpoint active QEMU disk: %s (pid %s)\n' "$src" "${proc##*/}" >&2
        exit 1
    fi
done
qemu-img convert -f qcow2 -O qcow2 "$src" "$dst"
qemu-img info "$dst"
