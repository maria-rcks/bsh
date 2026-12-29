#!/bin/bash
# Build a small static Linux binary: Blood emits LLVM IR, clang and lld link it with a C library.
# usage: ./build.sh OUT                 with musl. Needs blood (last built with 0.0.20), clang, lld and musl-dev (musl-tools on Ubuntu)
#        BLIBC=DIR ./build.sh OUT       with blibc, where DIR is its out/lib. Needs glibc's headers (libc6-dev) instead of musl
#        CHECK=1 ./build.sh OUT         with a heap that notices damage, for tests
#        BOOKS=1 ./build.sh OUT         a shell that writes down its state before each subshell and stops when it is another one afterwards, for tests
#        MAIN=FILE.c ./build.sh OUT     the C program FILE with bsh's heap instead of the shell, see test/alloc.c
set -eu
here=$(cd "$(dirname "$0")" && pwd); out=$(realpath -m "$1")
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
src=$here/src
if [ -n "${CHECK-}" ]; then
  # A build that watches its heap, for tests: slower, and it ends when a block is damaged.
  cp -r "$src" "$w/src"; src=$w/src
  sed -i 's/^const CHECKED: bool = false$/const CHECKED: bool = true/' "$src/alloc.blood"
fi
if [ -n "${BOOKS-}" ]; then
  [ "$src" != "$here/src" ] || { cp -r "$src" "$w/src"; src=$w/src; }
  for f in $(sed -n '/^pub struct Sh {/,/^}/s/^    \([a-z_0-9]*\): .*/\1/p' "$src/state.blood"); do
    grep -qw -- "$f" "$src/watch.blood" || { echo "watch.blood doesn't know the field $f of Sh" >&2; exit 1; }
  done
  sed -i 's/^pub const WATCHED: bool = false$/pub const WATCHED: bool = true/' "$src/watch.blood"
fi
(cd "$src" && blood build bsh.main --emit ir -o "$w/ir" >/dev/null)
cflags=$(sed -n 's/^cflags: //p' "$w/ir/MANIFEST.txt" | sed 's/-fPIC/-fno-pic/')
# The runtime's crash reporter costs seven system calls per start; the default signal action stays.
sed -i '/^@llvm.global_ctors = /d' "$w"/ir/*.ll
# Blood's block cache reads /proc/self/environ and maps 2 MiB before the first allocation. Start with
# it settled as BLOOD_RT_NOCACHE=1 would leave it (0x80000000 | 0x20000000), so blocks are malloc's.
# TLS_FLAGS is the first word. Blood 0.0.23 starts it at zero, earlier releases set bit 32.
# Accept only these two 512-byte initializers and keep all bits except the two we set.
tls='@__blood_rt_tls = hidden thread_local(initialexec) global'
case $(grep -h '^@__blood_rt_tls = ' "$w"/ir/*-rt.ll) in
  "$tls { i64, [63 x i64] } { i64 4294967296, [63 x i64] zeroinitializer }, align 16") flags=4294967296 ;;
  "$tls [512 x i8] zeroinitializer, align 16") flags=0 ;;
  *) echo "build: the runtime's thread state moved" >&2; exit 1 ;;
esac
flags=$((flags | 0x80000000 | 0x20000000))
sed -i "s/^@__blood_rt_tls = .*/$tls { i64, [63 x i64] } { i64 $flags, [63 x i64] zeroinitializer }, align 16/" "$w"/ir/*-rt.ll
# What bsh exports to C are parts of its own runtime, such as malloc. Blood's wrapper around an exported function saves an
# arena and frames, which would ask for memory itself: only the call in it stays.
for f in $(grep -l '^define ccc .* @bsh_' "$w"/ir/*.ll); do
  awk '/^define ccc .* @bsh_/ { print; print "entry:"; void = $3 == "void"; type = $3; skip = 1; next }
    skip && /call fastcc .* @"?blood\$/ { print; print void ? "  ret void" : "  ret " type " %r"; found = 1 }
    skip && /^}/ { if (!found) exit 1; skip = found = 0 }
    !skip' "$f" > "$w/plain" && mv "$w/plain" "$f" || { echo "the shape of exported functions changed; check build.sh" >&2; exit 1; }
done
mkdir "$w/o"
cp "$here/src/prim.ll" "$w/ir/"
# main is in glue.c, which gives the shell a larger stack first, or in the C program.
sed -i 's/@main(/@bsh_main(/' "$w"/ir/*-entry.ll
[ -z "${MAIN-}" ] || main=$(realpath "$MAIN")
ls "$w"/ir/*.ll | xargs -P "$(nproc)" -I{} sh -c 'clang -c '"$cflags"' -flto=full "$1" -o "$2/$(basename "$1").o"' _ {} "$w/o"
m=$(realpath "${BLIBC:-${MUSL:-/usr/lib/x86_64-linux-musl}}")
# blibc has the layouts of glibc's headers, musl its own.
if ar t "$m/libc.a" | grep -qx backtrace.o; then headers=()
else headers=(-nostdinc -isystem "${MUSLINC:-/usr/include/x86_64-linux-musl}" -isystem "$(clang -print-resource-dir)/include")
fi
clang -c -O2 -march=x86-64-v2 -fno-pic -fno-stack-protector -U_FORTIFY_SOURCE "${headers[@]}" "$here/src/glue.c" -o "$w/o/glue.o"
[ -z "${main-}" ] || clang -c -O1 -fno-builtin -fno-pic -fno-stack-protector -U_FORTIFY_SOURCE "${headers[@]}" "$main" -o "$w/o/main.o"
# A page that a start touches costs it a page fault, so what nearly every script runs stands side by side, in the order of
# its first use: src/order.txt, as `qemu-x86_64 -d in_asm` told it from a build with KEEP=1. Names that aren't there any
# more do no harm. The compiler puts a hash behind each name.
grep -h '^define ' "$w"/ir/*.ll | grep -o '@"\{0,1\}[^"(]*' | tr -d '@"' |
  sed -E 'h; s/\$[0-9a-f]{16,}(\$blood)?$//; s/^blood\$bsh_bsh\./bsh./; s/^blood\$//; G; s/\n/ /' > "$w/names"
awk 'NR == FNR { all[$1] = all[$1] $2 "\n"; next } $1 in all { printf "%s", all[$1]; next } { print $1 }' "$w/names" "$here/src/order.txt" > "$w/order"
strip=(-Wl,-s); [ -z "${KEEP-}" ] || strip=()
# Share instruction sequences only when doing so saves at least 16 bytes.
# Outlining smaller repeats slows tight pipeline loops. Keep sparse switches
# out of jump tables, where each entry costs eight bytes in this static build.
clang -O2 -march=x86-64-v3 -flto=full -fuse-ld=lld -static -nostdlib \
  -Wl,-mllvm,-enable-machine-outliner=always,-mllvm,-outliner-benefit-threshold=16 \
  -Wl,-mllvm,-jump-table-density=40 \
  -Wl,--gc-sections -Wl,-O2 "${strip[@]}" -Wl,--build-id=none \
  -Wl,-z,norelro -Wl,-z,noseparate-code -Wl,--symbol-ordering-file="$w/order" -Wl,--no-warn-symbol-ordering "$m/crt1.o" "$m/crti.o" "$w"/o/*.o "$m/libc.a" "$(clang --print-libgcc-file-name)" "$m/crtn.o" -o "$out"
