#!/usr/bin/env bash
# Build only; on Debian guest. Safe to compile on its stock kernel.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/env.sh
stage=${1:?07 08 09 10 or advanced}
case "$stage" in 07|08|09|10) src="stages/task$stage.rs";; advanced) src=stages/advanced.rs;; *) exit 2;; esac
[[ $(make -s -C "$KDIR" ARCH=x86 LLVM="$LLVM" kernelrelease) == 7.3.7-rfl-lab ]]
mkdir -p "out/$stage" logs
rm -f "out/$stage/rfl_lab.ko" "out/$stage/SHA256SUMS"
cp module/Kbuild module/Makefile "out/$stage/"
cp "$src" "out/$stage/rfl_lab.rs"
make -C "out/$stage" KDIR="$KDIR" clean
make -C "out/$stage" KDIR="$KDIR" 2>&1 | tee "logs/$stage-build.log"
(cd "out/$stage"; sha256sum rfl_lab.ko rfl_lab.rs >SHA256SUMS)
