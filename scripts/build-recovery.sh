#!/bin/bash
# build-recovery.sh -- Tier-2 recovery image builder.
#
# Produces a REAL signed recovery UKI (kernelcache-recovery.efi) instead of the current
# `cp kernelcache.efi kernelcache-recovery.efi` copy (package.sh:80). The recovery env is
# self-contained in the UKI's embedded initramfs (so the loader's Ed25519 over the whole
# UKI already verifies it -- no separate dm-verity needed): wpa_supplicant + the wifi
# firmware + the atom-recovery binary, which takes its own DHCP lease, brings
# up Wi-Fi directly and re-downloads, verifies, and reinstalls a signed image.
# atom-recovery is also /init: it mounts the installed system itself, so the recovery
# carries no shell and no BusyBox.
#
# usage: build-recovery.sh   (run from the singularity-os repo root, after a normal build)
set -eu
REPO_DIR="$(pwd)"
. "${REPO_DIR}/scripts/arch.sh"
SINTY_WORK_ROOT="${SINTY_WORK_ROOT:-${HOME}/sinty-work}"
mkdir -p "$SINTY_WORK_ROOT"
TARGET_DIR="${TARGET_DIR:-${BUILD_DIR}/target}"
KERNEL="${KERNEL:-${BUILD_DIR}/images/${KERNEL_IMAGE}}"
ATOMLOOPS="${ATOMLOOPS:-${REPO_DIR}/../AtomLoops}"
SINTY_RECOVERY="${SINTY_RECOVERY:-${REPO_DIR}/../sinty-recovery}"
ATOM_ROOT_PUB="${ATOM_ROOT_PUB:-${REPO_DIR}/package/atomloops/root.pub}"
ATOM_SIGNING_KEY="${ATOM_SIGNING_KEY:-${ATOMLOOPS}/signing-v1.key}"
if [ ! -x "$TARGET_DIR/usr/bin/atom-recovery" ]; then
	echo "build-recovery: atom-recovery not found in target" >&2
	exit 1
fi
STUB="$(efi_stub)"
OBJCOPY="$(pe_tool objcopy)"
OBJDUMP="$(pe_tool objdump)"
OUT="artifacts/kernelcache-recovery.efi"
WORK="$(mktemp -d "${SINTY_WORK_ROOT}/recovery.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK"/{bin,sbin,lib,lib64,usr/bin,usr/sbin,usr/lib,usr/libexec,usr/share,proc,sys,dev,tmp,newroot,run,boot/efi,var,etc,lib/firmware}

copy_bin() { # $1 name  $2 destdir(sbin/bin)
	for d in sbin usr/sbin bin usr/bin; do
		[ -e "$TARGET_DIR/$d/$1" ] && { cp -aL "$TARGET_DIR/$d/$1" "$WORK/$2/$1"; return 0; }
	done
	echo "build-recovery: $1 not found in target" >&2; return 1
}
# recursively copy a binary's NEEDED shared libs out of the target (transitive closure)
copy_libs() {
	local bin="$1" so d
	for so in $("${CROSS_READELF:-readelf}" -d "$bin" 2>/dev/null | sed -n 's/.*NEEDED.*\[\(.*\)\]/\1/p'); do
		[ -e "$WORK/lib/$so" ] && continue # already staged -> stop the recursion
		for d in lib usr/lib; do
			if [ -e "$TARGET_DIR/$d/$so" ]; then
				cp -aL "$TARGET_DIR/$d/$so" "$WORK/lib/$so"
				copy_libs "$WORK/lib/$so" # recurse into the lib's own deps
				break
			fi
		done
	done
}

echo "[recovery] staging the module loader and wifi"
copy_bin kmod bin
ln -sf ../bin/kmod "$WORK/sbin/modprobe"
copy_bin wpa_supplicant sbin || echo "  (wpa_supplicant missing -- add BR2_PACKAGE_WPA_SUPPLICANT)"
copy_bin fsck.f2fs sbin
copy_bin resize.f2fs sbin
for b in "$WORK"/bin/* "$WORK"/sbin/* "$WORK"/usr/bin/*; do [ -f "$b" ] && [ ! -L "$b" ] && copy_libs "$b"; done
cp -aL "$TARGET_DIR/lib/ld-linux-x86-64.so.2" "$WORK/lib/" 2>/dev/null || true
rm -rf "$WORK/lib64"; ln -sf lib "$WORK/lib64"

echo "[recovery] staging storage, TPM and graphics runtime"
if [ -d "$TARGET_DIR/lib/modules" ]; then
	cp -a "$TARGET_DIR/lib/modules" "$WORK/lib/"
else
	echo "build-recovery: kernel modules missing from target" >&2
	exit 1
fi
copy_bin sintykey usr/bin
if [ ! -x "$TARGET_DIR/usr/libexec/sintykey-tpm" ]; then
	echo "build-recovery: sintykey-tpm not found in target" >&2
	exit 1
fi
cp -aL "$TARGET_DIR/usr/libexec/sintykey-tpm" "$WORK/usr/libexec/sintykey-tpm"
copy_libs "$WORK/usr/bin/sintykey"
copy_libs "$WORK/usr/libexec/sintykey-tpm"
if [ ! -e "$TARGET_DIR/usr/lib/libtss2-tcti-device.so.0" ]; then
	echo "build-recovery: TPM device TCTI not found in target" >&2
	exit 1
fi
cp -aL "$TARGET_DIR/usr/lib/libtss2-tcti-device.so.0" "$WORK/lib/libtss2-tcti-device.so.0"
if copy_bin sinty-recovery-ui usr/bin; then
	copy_libs "$WORK/usr/bin/sinty-recovery-ui"
	cp -a "$TARGET_DIR/etc/fonts" "$WORK/etc/" 2>/dev/null || true
	mkdir -p "$WORK/usr/share/fonts"
	cp -a "$TARGET_DIR/usr/share/fonts/." "$WORK/usr/share/fonts/" 2>/dev/null || true
	cp -a "$TARGET_DIR/usr/share/fontconfig" "$WORK/usr/share/" 2>/dev/null || true
	mkdir -p "$WORK/usr/share/singularity"
	cp -a "$TARGET_DIR/usr/share/singularity/splash-logo.png" "$WORK/usr/share/singularity/" 2>/dev/null || true
	cp -a "$TARGET_DIR/usr/share/X11" "$WORK/usr/share/" 2>/dev/null || true
	cp -a "$TARGET_DIR/usr/lib/gdk-pixbuf-2.0" "$WORK/usr/lib/" 2>/dev/null || true
else
	echo "  (sinty-recovery-ui missing, text recovery remains available)"
fi

echo "[recovery] staging atom-recovery with the libraries it loads"
cp -aL "$TARGET_DIR/usr/bin/atom-recovery" "$WORK/sbin/atom-recovery"
copy_libs "$WORK/sbin/atom-recovery"
# the embedded ROOT trust anchor: atom-recovery verifies every re-downloaded image against it
# (independent of the possibly-dead main system). Same ROOT key the loader is built with.
mkdir -p "$WORK/etc/atom"
cp "$ATOM_ROOT_PUB" "$WORK/etc/atom/root.pub"
if [ -f "$TARGET_DIR/usr/lib/atomloops/loader.efi" ] && [ -f "$TARGET_DIR/usr/lib/atomloops/loader.efi.sig" ]; then
	mkdir -p "$WORK/usr/lib/atomloops"
	cp -aL "$TARGET_DIR/usr/lib/atomloops/loader.efi" "$TARGET_DIR/usr/lib/atomloops/loader.efi.sig" "$WORK/usr/lib/atomloops/"
else
	echo "  (signed loader missing from target, loader repair unavailable)"
fi

echo "[recovery] network firmware ONLY (no audio/gpu -- recovery just needs to get online)"
mkdir -p "$WORK/lib/firmware/mediatek"
cp -a "$TARGET_DIR"/lib/firmware/iwlwifi-*.ucode "$TARGET_DIR"/lib/firmware/iwlwifi-*.ucode.xz "$WORK/lib/firmware/" 2>/dev/null || true
cp -a "$TARGET_DIR"/lib/firmware/regulatory.db* "$WORK/lib/firmware/" 2>/dev/null || true
cp -a "$TARGET_DIR"/lib/firmware/mediatek/mt76* "$TARGET_DIR"/lib/firmware/mediatek/mt79* \
      "$TARGET_DIR"/lib/firmware/mediatek/WIFI_* "$WORK/lib/firmware/mediatek/" 2>/dev/null || true
for sub in rtl_nic rtw88 rtw89 ath10k ath11k ath12k brcm cypress; do
	cp -a "$TARGET_DIR"/lib/firmware/$sub "$WORK/lib/firmware/" 2>/dev/null || true
done
sh "$REPO_DIR/scripts/slim-recovery.sh" "$WORK" "$TARGET_DIR/lib/firmware"

echo "[recovery] /init -> atom-recovery"
ln -sf sbin/atom-recovery "$WORK/init"

_scripts=$(find "$WORK" -type f -perm /111 -print0 | xargs -0 -r awk 'FNR == 1 { if ($0 ~ /^#!/) print FILENAME; nextfile }')
if [ -n "$_scripts" ] || [ -e "$WORK/bin/sh" ] || [ -e "$WORK/sbin/sh" ]; then
	echo "build-recovery: the recovery must carry no shell and no scripts:" >&2
	printf '%s\n' "$_scripts" >&2
	exit 1
fi

echo "[recovery] cpio.xz"
find "$WORK" -exec touch -h -d "@${SOURCE_DATE_EPOCH:-0}" {} +
( cd "$WORK" && find . | LC_ALL=C sort | cpio -o -H newc -R 0:0 --reproducible --quiet | xz -9 --check=crc32 --threads=1 ) > artifacts/recovery-initrd.cpio.xz

echo "[recovery] UKI (kernel + recovery initramfs + recovery cmdline)"
BASE=$((16#$("$OBJDUMP" -p "$STUB" | awk '/ImageBase/{print $2}')))
vma() { printf '0x%x' $((BASE + $1)); } # place sections ABOVE the stub's ImageBase (like package.sh)
INITRD_OFF="$(uki_initrd_offset "$KERNEL")"
printf 'console=ttyS0 console=tty0 quiet loglevel=3 vt.global_cursor_default=0 atom.recovery=1 ro\n' > artifacts/recovery-cmdline.txt
"$OBJCOPY" \
	--add-section .cmdline=artifacts/recovery-cmdline.txt --change-section-vma .cmdline=$(vma 0x110000) \
	--add-section .linux="$KERNEL"                        --change-section-vma .linux=$(vma 0x200000) \
	--add-section .initrd=artifacts/recovery-initrd.cpio.xz --change-section-vma .initrd=$(vma "$INITRD_OFF") \
	"$STUB" "$OUT"
uki_add_dtbs "$OUT"
if [ -n "${ATOM_UNSIGNED:-}" ]; then
	echo "[recovery] DONE unsigned: $OUT"
	exit 0
fi
echo "[recovery] signing"
"${ATOM_SIGN:-$(bash "$REPO_DIR/scripts/atomloops-tool.sh" atom-sign)}" sign --manifest "$REPO_DIR/$OUT" --priv "$ATOM_SIGNING_KEY"
echo "[recovery] DONE: $OUT ($(du -h "$OUT" | cut -f1)) + $OUT.sig -- wire into package.sh (replace the cp)"
