#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ $(uname -r) == 7.3.7-rfl-lab ]] || { echo 'Boot the lab kernel in QEMU' >&2; exit 1; }
stage=${1:?07 08 09 10 or advanced}
case "$stage" in
 07) mode=smoke;; 08) mode=reject-open;; 09) mode=open;; 10) mode=central;;
 advanced) mode=advanced;; *) exit 2;;
esac
(cd "out/$stage"; sha256sum -c SHA256SUMS)
mkdir -p logs
sudo -v
trap 'sudo dmesg >"logs/$stage-dmesg.log" || true' EXIT
bash tests/run.sh "$mode" "$PWD/out/$stage/rfl_lab.ko" 2>&1 | tee "logs/$stage-guest.log"
