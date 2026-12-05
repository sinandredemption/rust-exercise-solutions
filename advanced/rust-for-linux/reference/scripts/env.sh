# Source on the Debian guest as the build user, not root.
export KDIR="${KDIR:-$HOME/rfl-work/linux-7.3.7}"
export LLVM="${LLVM:--19}"
export LIBCLANG_PATH="${LIBCLANG_PATH:-/usr/lib/llvm-19/lib}"
if [[ -z ${RUST_LIB_SRC:-} ]]; then
    base=$(rustc --print sysroot)
    version=$(rustc --version | cut -d' ' -f2)
    for library in "$base/lib/rustlib/src/rust/library" "/usr/src/rustc-$version/library"; do
        if [[ -f $library/core/src/lib.rs ]]; then
            export RUST_LIB_SRC="$library"
            break
        fi
    done
fi
