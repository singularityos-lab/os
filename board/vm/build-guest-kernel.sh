#!/bin/sh
set -eu
src=$1
work=$2
board=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$work"
cd "$work"
rm -rf linux
mkdir linux
tar xf "$src" -C linux --strip-components=1
cd linux
for patch in "$board"/linux/patches-common/*.patch; do
    patch -p1 -s < "$patch"
done
make -s x86_64_defconfig
scripts/kconfig/merge_config.sh -m .config "$board/vm/linux-guest.fragment" >/dev/null
make -s olddefconfig
make -s -j"$(nproc)" CC="${KERNEL_CC:-gcc}" bzImage
missing=$(grep -v '^#' "$board/vm/linux-guest.fragment" | grep '=y$' | while read -r line; do grep -qx "$line" .config || echo "$line"; done)
[ -z "$missing" ] || { echo "not applied: $missing" >&2; exit 1; }
cp arch/x86/boot/bzImage "$work/kernel"
