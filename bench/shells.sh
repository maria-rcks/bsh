#!/bin/bash
# shells.sh DIR : put the opponents that Ubuntu 24.04 doesn't have, or only old, into DIR/bin.
# The others: apt-get install dash busybox-static mksh ksh yash zsh
set -eu
dir=$(realpath -m "$1"); mkdir -p "$dir/bin"
get() { # url, sha256
  local d; d=$(mktemp -d); curl -fsSL "$1" -o "$d/a"
  echo "$2  $d/a" | sha256sum -c - >&2; echo "$d"
}
hub=https://github.com
brush=0.5.0 fish=4.10.0 nu=0.118.0 oils=0.38.0
sum() { gh_sum=$(curl -fsSL "$1" | awk '{print $1; exit}'); echo "$gh_sum"; }

u=$hub/reubeno/brush/releases/download/brush-shell-v$brush/brush-x86_64-unknown-linux-musl
d=$(get "$u.tar.gz" "$(sum "$u.sha256")"); mkdir "$d/x"; tar -xzf "$d/a" -C "$d/x"; install "$(find "$d/x" -name brush -type f | head -1)" "$dir/bin/brush"

u=$hub/nushell/nushell/releases/download/$nu
f=nu-$nu-x86_64-unknown-linux-musl.tar.gz
d=$(get "$u/$f" "$(curl -fsSL "$u/SHA256SUMS" | awk -v f="$f" '$2 == f {print $1}')"); mkdir "$d/x"; tar -xzf "$d/a" -C "$d/x"; install "$(find "$d/x" -name nu -type f | head -1)" "$dir/bin/nu"

# fish publishes no checksum file, only signatures.
d=$(mktemp -d); curl -fsSL "$hub/fish-shell/fish-shell/releases/download/$fish/fish-$fish-linux-x86_64.tar.xz" -o "$d/a"
mkdir "$d/x"; tar -xJf "$d/a" -C "$d/x"; install "$(find "$d/x" -name fish -type f -perm -u+x | head -1)" "$dir/bin/fish"

if [ ! -x "$dir/bin/osh" ]; then
  d=$(mktemp -d); curl -fsSL "https://oils.pub/download/oils-for-unix-$oils.tar.gz" | tar -xz -C "$d"
  (cd "$d/oils-for-unix-$oils"; ./configure >/dev/null; _build/oils.sh >/dev/null 2>&1; install "$(find _bin -name oils-for-unix.stripped | head -1)" "$dir/bin/oils-for-unix")
  ln -sf oils-for-unix "$dir/bin/osh"
fi
"$dir/bin/brush" --version; "$dir/bin/fish" --version; "$dir/bin/nu" --version; "$dir/bin/osh" --version | head -1
