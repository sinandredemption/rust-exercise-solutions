#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mode=${1:?specify test mode}
case $mode in smoke|reject-open|open|central|advanced);; *) exit 2;; esac
ko=${2:?pass absolute path to rfl_lab.ko}
[[ $(uname -r) == 7.3.7-rfl-lab ]]
modinfo_bin=$(command -v modinfo || true)
if [[ -z $modinfo_bin && -x /usr/sbin/modinfo ]]; then modinfo_bin=/usr/sbin/modinfo; fi
[[ -n $modinfo_bin && $("$modinfo_bin" -F vermagic "$ko" | cut -d' ' -f1) == "$(uname -r)" ]]
[[ ! -e /sys/module/rfl_lab && ! -e /dev/rfl-lab ]]
cc -std=c11 -Wall -Wextra -Werror -O2 client.c -o client
init_before=0
exit_before=0
if [[ $mode == smoke ]]; then
    init_before=$(sudo dmesg | grep -Fc 'rfl_lab: smoke init' || true)
    exit_before=$(sudo dmesg | grep -Fc 'rfl_lab: smoke exit' || true)
fi
sudo insmod "$ko"
trap 'sudo rmmod rfl_lab || true' EXIT
if [[ $mode == smoke ]]; then
    test -d /sys/module/rfl_lab
    init_after=$(sudo dmesg | grep -Fc 'rfl_lab: smoke init' || true)
    [[ $init_after -gt $init_before ]]
    test ! -e /dev/rfl-lab
else
    sudo udevadm settle --timeout=10
    test -c /dev/rfl-lab
    [[ $(cut -d: -f1 /sys/class/misc/rfl-lab/dev) == 10 ]]
    sudo ./client "$mode"
fi
if [[ $mode == central || $mode == advanced ]]; then
    sudo bash -eu -c 'exec 9<>/dev/rfl-lab
        if rmmod rfl_lab; then echo "FAIL: removed with live fd" >&2; exit 1; fi
        test -d /sys/module/rfl_lab
        test -c /dev/rfl-lab
        exec 9>&-
        echo "PASS: unload refused with live fd"'
fi
sudo rmmod rfl_lab
trap - EXIT
if [[ $mode == smoke ]]; then
    exit_after=$(sudo dmesg | grep -Fc 'rfl_lab: smoke exit' || true)
    [[ $exit_after -gt $exit_before ]]
fi
sudo udevadm settle --timeout=10
[[ ! -e /dev/rfl-lab && ! -e /sys/class/misc/rfl-lab && ! -e /sys/module/rfl_lab ]]
sudo dmesg | grep 'rfl_lab:' | tail -n 20
echo "PASS: $mode cleanup"
