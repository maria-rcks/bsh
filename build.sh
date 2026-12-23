#!/bin/bash
# Build a small static Linux binary: Blood emits LLVM IR, clang and lld link it with a C library.
# usage: ./build.sh OUT                 with musl. Needs blood (last built with 0.0.20), clang, lld and musl-dev (musl-tools on Ubuntu)
#        BLIBC=DIR ./build.sh OUT       with blibc, where DIR is its out/lib. Needs glibc's headers (libc6-dev) instead of musl
set -eu
here=$(cd "$(dirname "$0")" && pwd); out=$(realpath -m "$1")
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
(cd "$here/src" && blood build bsh.main --emit ir -o "$w/ir" >/dev/null)
cflags=$(sed -n 's/^cflags: //p' "$w/ir/MANIFEST.txt" | sed 's/-fPIC/-fno-pic/')
# The runtime's crash reporter costs seven system calls per start; the default signal action stays.
sed -i '/^@llvm.global_ctors = /d' "$w"/ir/*.ll
# Blood's block cache reads /proc/self/environ and maps 2 MiB before the first allocation. Start with
# it settled as BLOOD_RT_NOCACHE=1 would leave it (0x80000000 | 0x20000000), so blocks are malloc's.
grep -q '^@__blood_rt_tls = .*{ i64 4294967296, ' "$w"/ir/*-rt.ll || { echo "the runtime's thread state moved; check build.sh" >&2; exit 1; }
sed -i '/^@__blood_rt_tls = /s/{ i64 4294967296, /{ i64 6979321856, /' "$w"/ir/*-rt.ll
mkdir "$w/o"
ls "$w"/ir/*.ll | xargs -P "$(nproc)" -I{} sh -c 'clang -c '"$cflags"' -flto=full "$1" -o "$2/$(basename "$1").o"' _ {} "$w/o"
m=$(realpath "${BLIBC:-${MUSL:-/usr/lib/x86_64-linux-musl}}")
# blibc has the layouts of glibc's headers, musl its own.
if ar t "$m/libc.a" | grep -qx backtrace.o; then headers=()
else headers=(-nostdinc -isystem "${MUSLINC:-/usr/include/x86_64-linux-musl}" -isystem "$(clang -print-resource-dir)/include")
fi
clang -c -O2 -march=x86-64-v2 -fno-pic -fno-stack-protector -U_FORTIFY_SOURCE "${headers[@]}" "$here/src/glue.c" -o "$w/o/glue.o"
clang -c -O2 -march=x86-64-v2 -fno-pic -fno-stack-protector -fno-builtin-malloc -fno-builtin-calloc -U_FORTIFY_SOURCE "${headers[@]}" "$here/src/alloc.c" -o "$w/o/alloc.o"
strip=(-Wl,-s); [ -z "${KEEP-}" ] || strip=()
clang -O2 -march=x86-64-v3 -flto=full -fuse-ld=lld -static -nostdlib -Wl,--gc-sections -Wl,-O2 "${strip[@]}" -Wl,--build-id=none \
  -Wl,-z,norelro -Wl,-z,noseparate-code "$m/crt1.o" "$m/crti.o" "$w"/o/*.o "$m/libc.a" "$(clang --print-libgcc-file-name)" "$m/crtn.o" -o "$out"
