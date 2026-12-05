#!/usr/bin/env bash
set -euo pipefail
[[ $(uname -r) == 7.3.7-rfl-lab ]]
if [[ -d /sys/module/rfl_lab ]]; then sudo rmmod rfl_lab; fi
sudo udevadm settle --timeout=10
[[ ! -e /sys/module/rfl_lab && ! -e /sys/class/misc/rfl-lab && ! -e /dev/rfl-lab ]]
echo 'PASS: module and node absent'
