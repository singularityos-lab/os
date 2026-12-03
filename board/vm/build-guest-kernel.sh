#!/bin/sh
set -eu
src=$1
work=$2
arch=${3:-x86_64}
board=$(cd "$(dirname "$0")/.." && pwd)
case "$arch" in
x86_64)
    defconfig=x86_64_defconfig
    image=arch/x86/boot/bzImage
    ;;
arm64)
    defconfig=defconfig
    image=arch/arm64/boot/Image
    ;;
*)
    echo "unknown architecture: $arch" >&2
    exit 1
    ;;
esac
mkdir -p "$work"
cd "$work"
rm -rf linux
mkdir linux
tar xf "$src" -C linux --strip-components=1
cd linux
for patch in "$board"/linux/patches-common/*.patch; do
    patch -p1 -s < "$patch"
done
fragments="$board/vm/linux-guest.fragment $board/vm/linux-guest-$arch.fragment"
make -s ARCH="$arch" $defconfig
scripts/kconfig/merge_config.sh -m .config $fragments >/dev/null
make -s ARCH="$arch" olddefconfig
make -s -j"$(nproc)" ARCH="$arch" CC="${KERNEL_CC:-${CROSS_COMPILE:-}gcc}" "$(basename "$image")"
missing=$(cat $fragments | grep -v '^#' | grep '=y$' | while read -r line; do grep -qx "$line" .config || echo "$line"; done)
[ -z "$missing" ] || { echo "not applied: $missing" >&2; exit 1; }
cp "$image" "$work/kernel"
