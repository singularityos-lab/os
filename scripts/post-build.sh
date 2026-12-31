#!/bin/sh

TARGET_DIR="$1"
SCRIPT_DIR="$(CDPATH= cd -- "$(dirname "$0")" && pwd)"

if ! SINTY_PRODUCT_VERSION="${SINTY_PRODUCT_VERSION:-$(cat "$SCRIPT_DIR/../release/product-version")}" \
    SINTY_PRODUCT_BUILD="${SINTY_PRODUCT_BUILD:-$(cat "$SCRIPT_DIR/../release/product-build")}" \
    ATOM_BUILD="${ATOM_BUILD:-}" \
        "$SCRIPT_DIR/write-os-release.sh" "$TARGET_DIR/usr/lib/os-release"; then
    echo "post-build: failed to write release identity" >&2
    exit 1
fi

# Restore merged-usr: stray real-file installs (e.g. keyutils' /bin/keyctl) can turn the
# /bin and /sbin merge symlinks into real directories, which breaks the rootfs devices
# table (/bin/busybox) and the kernel modprobe path (/sbin -> /usr/sbin). Re-merge them.
for _d in bin sbin; do
    if [ -d "$TARGET_DIR/$_d" ] && [ ! -L "$TARGET_DIR/$_d" ]; then
        cp -a "$TARGET_DIR/$_d/." "$TARGET_DIR/usr/$_d/" 2>/dev/null || true
        rm -rf "$TARGET_DIR/$_d"
        ln -sf "usr/$_d" "$TARGET_DIR/$_d"
    fi
done
[ -e "$TARGET_DIR/usr/sbin/arping" ] || ln -s ../bin/arping "$TARGET_DIR/usr/sbin/arping"
mkdir -p "$TARGET_DIR/usr/lib/atomloops/live"
ln -sfn ../var/lib/singularity/timezone "$TARGET_DIR/etc/timezone"


# Ensure the GSettings schema sources are present in the target (some packages
# install them only into staging), then compile the cache. Without a valid
# gschemas.compiled, GTK4/glib apps abort with SIGTRAP on first schema access.
: "${STAGING_DIR:?post-build: STAGING_DIR is not set}" "${HOST_DIR:?post-build: HOST_DIR is not set}"
_STG="$STAGING_DIR/usr/share/glib-2.0/schemas"
_TGT="$TARGET_DIR/usr/share/glib-2.0/schemas"
mkdir -p "$_TGT"
if ! ls "$_STG"/*.gschema.xml >/dev/null 2>&1; then
    echo "post-build: no GSettings schemas in $_STG" >&2
    exit 1
fi
cp -n "$_STG"/*.gschema.xml "$_TGT/"
for _e in "$_STG"/*.enums.xml; do
    [ -f "$_e" ] && cp -n "$_e" "$_TGT/"
done
"$HOST_DIR/bin/glib-compile-schemas" "$_TGT" >/dev/null
if [ ! -s "$_TGT/gschemas.compiled" ]; then
    echo "post-build: gschemas.compiled was not written" >&2
    exit 1
fi

_APPS="$TARGET_DIR/usr/share/applications"
awk -F= '
	FNR == 1 { id = FILENAME; sub(".*/", "", id) }
	/^MimeType=/ { n = split($2, m, ";"); for (i = 1; i <= n; i++) if (m[i] != "") apps[m[i]] = apps[m[i]] id ";" }
	END { print "[MIME Cache]"; for (t in apps) print t "=" apps[t] }
' "$_APPS"/*.desktop | { read -r h; echo "$h"; sort; } > "$_APPS/mimeinfo.cache"

# GIO module cache: without it, glib-networking's TLS backend (libgio{gnutls,openssl})
# is not registered, so libsoup (the Store's HTTP client) cannot do HTTPS. The rootfs
# is read-only at runtime, so the cache must be baked here.
_GIOMOD="$TARGET_DIR/usr/lib/gio/modules"
if [ -d "$_GIOMOD" ]; then
    "$HOST_DIR/bin/gio-querymodules" "$_GIOMOD" >/dev/null 2>&1 || true
fi

echo "[singularity] post-build: cleaning rootfs..."

# Remove docs
rm -rf "$TARGET_DIR/usr/share/doc"
rm -rf "$TARGET_DIR/usr/share/man"
rm -rf "$TARGET_DIR/usr/share/info"

# Only the translations of our own programs stay.
if [ -d "$TARGET_DIR/usr/share/locale" ]; then
    find "$TARGET_DIR/usr/share/locale" ! -type d ! -name 'sinty-*.mo' ! -name 'singularity*.mo' \
        ! -name 'libsingularity.mo' ! -name 'xdg-desktop-portal-singularity.mo' ! -name 'sit1.mo' ! -name 'labwc.mo' -delete
    find "$TARGET_DIR/usr/share/locale" -mindepth 1 -type d -empty -delete
fi
for _language in it es; do
    for _domain in singularity-desktop libsingularity sit1 singularity-installer singularity-files xdg-desktop-portal-singularity; do
        if [ ! -s "$TARGET_DIR/usr/share/locale/$_language/LC_MESSAGES/$_domain.mo" ]; then
            echo "post-build: the $_language translation of $_domain is missing" >&2
            exit 1
        fi
    done
done

# Remove headers
rm -rf "$TARGET_DIR/usr/include"

rm -f "$TARGET_DIR/usr/share/wayland-sessions/sinty-compositor.desktop"

# iwd is the wifi backend (NM wifi.backend=iwd); the system wpa_supplicant.service must not
# auto-start or it contends with iwd for the radio. Overlay-copy cannot remove a stale wants
# symlink, so drop it here. sinty-online still spawns its own wpa on demand.
rm -f "$TARGET_DIR/etc/systemd/system/graphical.target.wants/wpa_supplicant.service"
rm -f "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/wpa_supplicant.service"

# sinty-nm replaces the NetworkManager daemon: it owns org.freedesktop.NetworkManager,
# so the NM daemon must not also start (two owners of one name). The NM D-Bus policy
# stays (it lets root own the name).
# Drop the NM daemon unit and its wants from the target, which a stale target may retain.
rm -f "$TARGET_DIR/etc/systemd/system/NetworkManager.service"
rm -f "$TARGET_DIR/etc/systemd/system/graphical.target.wants/NetworkManager.service"
rm -f "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
rm -f "$TARGET_DIR/usr/lib/systemd/system/NetworkManager.service"
rm -f "$TARGET_DIR/usr/lib/systemd/system/multi-user.target.wants/NetworkManager.service"
rm -f "$TARGET_DIR/usr/share/dbus-1/system.d/nm-dispatcher.conf" "$TARGET_DIR/usr/share/dbus-1/system.d/nm-priv-helper.conf"

# Boot path is dbus -> iwd -> sinty-nm only.

rm -f "$TARGET_DIR/usr/bin/udevd" "$TARGET_DIR/sbin/udevd" "$TARGET_DIR/usr/sbin/udevd"
rm -f "$TARGET_DIR/usr/bin/seatd" "$TARGET_DIR/usr/bin/seatd-launch"
rm -f "$TARGET_DIR/usr/bin/greetd" "$TARGET_DIR/usr/bin/agreety"
rm -f "$TARGET_DIR/usr/lib/systemd/system/seatd.service" "$TARGET_DIR/usr/lib/systemd/system/greetd.service"
rm -f "$TARGET_DIR/usr/lib/systemd/system/systemd-udevd.service" "$TARGET_DIR/usr/lib/systemd/system/udev-coldplug.service"
rm -f "$TARGET_DIR"/etc/systemd/system/*.wants/seatd.service "$TARGET_DIR"/etc/systemd/system/*.wants/greetd.service
rm -f "$TARGET_DIR"/etc/systemd/system/*.wants/systemd-udevd.service "$TARGET_DIR"/etc/systemd/system/*.wants/udev-coldplug.service
rm -f "$TARGET_DIR/etc/systemd/system/sysinit.target.wants/sinty-logind.service"
install -D -m 0644 "$TARGET_DIR/etc/greetd/config.toml" "$TARGET_DIR/usr/share/sinty/greetd.toml"
rm -rf "$TARGET_DIR/etc/systemd/system/seatd.service.d"
rm -f "$TARGET_DIR/usr/lib/systemd/system/polkit-agent-helper.socket" "$TARGET_DIR/usr/lib/systemd/system/polkit-agent-helper@.service"
rm -f "$TARGET_DIR"/etc/systemd/system/*.wants/polkit-agent-helper.socket "$TARGET_DIR"/usr/lib/systemd/system/*.wants/polkit-agent-helper.socket
if [ -x "$TARGET_DIR/usr/bin/sinty-devadm" ]; then
	ln -sf sinty-devadm "$TARGET_DIR/usr/bin/udevadm"
fi

rm -f "$TARGET_DIR/usr/libexec/upowerd" "$TARGET_DIR/usr/lib/systemd/system/upower.service"
rm -f "$TARGET_DIR/usr/libexec/power-profiles-daemon" "$TARGET_DIR/usr/bin/powerprofilesctl" "$TARGET_DIR/usr/sbin/thermald"
rm -f "$TARGET_DIR/usr/lib/systemd/system/power-profiles-daemon.service" "$TARGET_DIR/usr/lib/systemd/system/thermald.service"
rm -f "$TARGET_DIR"/etc/systemd/system/*.wants/upower.service "$TARGET_DIR"/etc/systemd/system/*.wants/power-profiles-daemon.service "$TARGET_DIR"/etc/systemd/system/*.wants/thermald.service
rm -f "$TARGET_DIR"/usr/lib/systemd/system/*.wants/power-profiles-daemon.service "$TARGET_DIR"/usr/lib/systemd/system/*.wants/thermald.service
rm -f "$TARGET_DIR/usr/share/dbus-1/system.d/org.freedesktop.thermald.conf" "$TARGET_DIR/usr/share/dbus-1/system-services/org.freedesktop.thermald.service"
rm -f "$TARGET_DIR/usr/libexec/udisks2/udisksd" "$TARGET_DIR/usr/lib/systemd/system/udisks2.service"
rm -f "$TARGET_DIR/usr/libexec/accounts-daemon" "$TARGET_DIR/usr/lib/systemd/system/accounts-daemon.service"
rm -f "$TARGET_DIR/usr/share/dbus-1/system-services/org.freedesktop.Accounts.service"
rm -f "$TARGET_DIR"/etc/systemd/system/*.wants/udisks2.service "$TARGET_DIR"/etc/systemd/system/*.wants/accounts-daemon.service
if [ -x "$TARGET_DIR/usr/libexec/sinty-diskd" ]; then
	printf '[D-BUS Service]\nName=org.freedesktop.UDisks2\nExec=/usr/libexec/sinty-diskd\nUser=root\n' > "$TARGET_DIR/usr/share/dbus-1/system-services/org.freedesktop.UDisks2.service"
fi
if [ -x "$TARGET_DIR/usr/libexec/sinty-powerd" ]; then
	for n in org.freedesktop.UPower org.freedesktop.UPower.PowerProfiles net.hadess.PowerProfiles; do
		printf '[D-BUS Service]\nName=%s\nExec=/usr/libexec/sinty-powerd\nUser=root\n' "$n" > "$TARGET_DIR/usr/share/dbus-1/system-services/$n.service"
	done
fi

# The runtime recovery agent owns the narrow bootloader policy socket used by
# Settings. Enable it only when the package installed the agent binary.
mkdir -p "$TARGET_DIR/etc/systemd/system/multi-user.target.wants"
if [ -x "$TARGET_DIR/usr/bin/atom-recovery" ]; then
    ln -sf /usr/lib/systemd/system/atom-recovery.service \
        "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/atom-recovery.service"
else
    rm -f "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/atom-recovery.service"
fi
if [ -x "$TARGET_DIR/usr/bin/sdbd" ]; then
    ln -sf /usr/lib/systemd/system/sdbd.service \
        "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/sdbd.service"
else
    rm -f "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/sdbd.service"
fi
if [ -x "$TARGET_DIR/usr/libexec/sinty-usb-link" ]; then
    ln -sf /usr/lib/systemd/system/sinty-usb-link.service \
        "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/sinty-usb-link.service"
else
    rm -f "$TARGET_DIR/etc/systemd/system/multi-user.target.wants/sinty-usb-link.service"
fi

# Remove static libs
find "$TARGET_DIR" -name "*.a" -delete
find "$TARGET_DIR" -name "*.la" -delete

# Strip binaries
find "$TARGET_DIR/usr/bin" -type f -exec strip --strip-all {} \; 2>/dev/null || true
find "$TARGET_DIR/usr/sbin" -type f -exec strip --strip-all {} \; 2>/dev/null || true
find "$TARGET_DIR/bin" -type f -exec strip --strip-all {} \; 2>/dev/null || true
find "$TARGET_DIR/sbin" -type f -exec strip --strip-all {} \; 2>/dev/null || true

# Helper paths: pam_unix and getty look in /usr/sbin, binaries are in /usr/bin
for b in unix_chkpwd agetty; do
	if [ -e "$TARGET_DIR/usr/bin/$b" ] && [ ! -e "$TARGET_DIR/usr/sbin/$b" ]; then
		ln -sf "../bin/$b" "$TARGET_DIR/usr/sbin/$b"
	fi
done

echo "[singularity] post-build: done. Rootfs size: $(du -sh $TARGET_DIR | cut -f1)"

# Some new packages (udisks/deps) drop /etc/ld.so.conf(.d); buildroot's target-finalize
# rejects them on a glibc-merged target. Remove so finalize passes.
rm -f "$TARGET_DIR/etc/ld.so.conf"
rm -rf "$TARGET_DIR/etc/ld.so.conf.d"

# The kernel's request_module() uses CONFIG_MODPROBE_PATH=/sbin/modprobe (= /usr/sbin/modprobe
# via the /sbin->usr/sbin merge). Buildroot ships modprobe only in /usr/bin, so kernel-initiated
# module autoload (iwlmvm -> wlan0, etc.) silently fails. Provide the sbin entrypoints.
for _t in modprobe depmod insmod rmmod lsmod; do
    ln -sf /usr/bin/kmod "$TARGET_DIR/usr/sbin/$_t"
done

mkdir -p "$TARGET_DIR/var/cache/fontconfig"

# De-systemd: /usr/lib/libsystemd.so.0 is the shim (the 66 sd_* consumers link it by SONAME;
# with systemd removed nothing else provides it). The libsystemd-shim package installs it, so
# nothing is copied in here -- a copy from outside the tree would silently ship a binary that
# does not match these sources, and a missing sd_* symbol only surfaces as a dlopen failure at
# runtime (an unloadable PAM module costs the whole session).
if [ ! -f "$TARGET_DIR/usr/lib/libsystemd.so.0" ]; then
    echo "post-build: /usr/lib/libsystemd.so.0 missing -- is libsystemd-shim enabled?" >&2
    exit 1
fi

# De-systemd: purge stale systemd files the incremental build leaves behind (buildroot does
# not remove a disabled package's target files). sinit is PID1; systemd's units/binaries must
# not linger (sinit reads *.target.wants and would trip on stale units). The shim's
# libsystemd.so.0 stays; the real 0.41.0 and the systemd tree go.
# SURGICAL: remove only the systemd daemon executables + the real libsystemd; KEEP the unit
# files under /usr/lib/systemd/system and /etc/systemd/system -- sinit READS those (services +
# *.target.wants). Wiping them left graphical.target empty (no services started).
find "$TARGET_DIR/usr/lib/systemd" -maxdepth 1 -type f -name 'systemd*' -delete 2>/dev/null || true
rm -f "$TARGET_DIR/usr/lib/libsystemd.so.0.41.0" "$TARGET_DIR/usr/bin/init" 2>/dev/null || true
rm -rf "$TARGET_DIR/usr/lib/systemd/user" 2>/dev/null || true
# keep our systemctl->sinit alias

# NetworkManager refuses keyfile connections that are not 0600; the overlay copy lands 0644.
chmod 600 "$TARGET_DIR"/etc/NetworkManager/system-connections/*.nmconnection 2>/dev/null || true

# atom-probe key/token must stay 0600 (overlay copy lands 0644); dir 0700.
chmod 700 "$TARGET_DIR/root/.atom-probe" 2>/dev/null || true
chmod 600 "$TARGET_DIR"/root/.atom-probe/token "$TARGET_DIR"/root/.atom-probe/probe.key 2>/dev/null || true

# Ubuntu-parity firmware: the buildroot linux-firmware selection ships only a few
# blobs (whack-a-mole per machine). A general OS ships a broad set so drivers already in
# the kernel can init generic wifi/GPU/BT out of the box; per-card verification stays a
# hardware test, this only provides the capability. Mode: none | curated | full.
_FW_MODE="curated"
_FW_SRC=""
for _d in "$(dirname "$TARGET_DIR")"/build/linux-firmware-*/; do
    [ -f "$_d/.stamp_target_installed" ] && _FW_SRC="$_d"
done
if [ "$_FW_MODE" != "none" ] && [ -n "$_FW_SRC" ]; then
    _FW_DST="$TARGET_DIR/usr/lib/firmware"
    _FW_STAGE="$(dirname "$TARGET_DIR")/build/sinty-firmware"
    rm -rf "$_FW_STAGE"
    mkdir -p "$_FW_STAGE" "$_FW_DST"
    ( cd "$_FW_SRC" && sh ./copy-firmware.sh "$_FW_STAGE" ) || { echo "post-build: copy-firmware.sh failed for $_FW_SRC" >&2; exit 1; }
    if [ "$_FW_MODE" = "curated" ]; then
        # keep all wifi/GPU/BT/Intel-audio; drop server NICs, video codecs, cameras,
        # obscure SoC/modem blobs a laptop desktop never loads.
        rm -rf "$_FW_STAGE"/netronome "$_FW_STAGE"/mellanox "$_FW_STAGE"/qed "$_FW_STAGE"/bnx2x \
               "$_FW_STAGE"/liquidio "$_FW_STAGE"/cxgb4 "$_FW_STAGE"/dpaa2 "$_FW_STAGE"/br-firmware.tar \
               "$_FW_STAGE"/ti-connectivity "$_FW_STAGE"/ueagle-atm \
               "$_FW_STAGE"/dsp56k "$_FW_STAGE"/matrox "$_FW_STAGE"/ositech
        grep -q '^BR2_aarch64=y' "${BR2_CONFIG}" 2>/dev/null || rm -rf "$_FW_STAGE"/qcom
        find "$_FW_STAGE" -xtype l -delete
    fi
    # DEVICE-FIX(qcom): the Qualcomm remote processors fetch their files through tqftpserv and pd-mapper, which read them from userspace and cannot decompress, so these trees stay uncompressed
    XZ="${HOST_DIR}/bin/xz" python3 "$SCRIPT_DIR/compress-firmware.py" "$_FW_STAGE" qcom ath10k/WCN3990 || { echo "post-build: firmware compression failed" >&2; exit 1; }
    ( cd "$_FW_STAGE" && find . \( -type f -o -type l \) -name '*.xz' ) | while read -r _f; do
        _plain="$_FW_DST/${_f%.xz}"
        if [ -e "$_plain" ] || [ -L "$_plain" ]; then rm -f "$_plain"; fi
    done
    cp -a --remove-destination "$_FW_STAGE"/. "$_FW_DST"/
    rm -rf "$_FW_STAGE"
    # DEVICE-FIX(uno-q): the QCM2290 modem fetches wlanmdsp.mbn through tqftpserv from the directory of its own firmware; linux-firmware ships it only under ath10k, so without this link the modem never brings up wifi
    if [ -f "$_FW_DST/ath10k/WCN3990/hw1.0/qcm2290/wlanmdsp.mbn" ] && [ -d "$_FW_DST/qcom/qcm2290" ] && [ ! -e "$_FW_DST/qcom/qcm2290/wlanmdsp.mbn" ]; then
        ln -s ../../ath10k/WCN3990/hw1.0/qcm2290/wlanmdsp.mbn "$_FW_DST/qcom/qcm2290/wlanmdsp.mbn"
    fi
fi

# Audio is PipeWire (pipewire + wireplumber + pipewire-pulse started by the session
# launcher); the legacy PulseAudio DAEMON must not ship, or its libpulse autospawn
# grabs the ALSA card and yields the Dummy Output. Remove only the daemon binary and
# its configs (autospawn is also disabled in /etc/pulse/client.conf). KEEP the pulse
# CLIENT libraries under /usr/lib/pulseaudio (libpulsecommon-*.so) and libpulse.so.0:
# singularity-desktop links libpulse for volume, and libpulse.so.0 dlopens
# libpulsecommon, so deleting that dir made the shell exit 127 (missing lib) and the
# session go black. The daemon-only module dirs are left in place, inert without the daemon.
rm -f "$TARGET_DIR/usr/bin/pulseaudio" \
      "$TARGET_DIR/usr/share/dbus-1/system.d/pulseaudio-system.conf" \
      "$TARGET_DIR/etc/pulse/system.pa" "$TARGET_DIR/etc/pulse/default.pa" 2>/dev/null || true

while IFS= read -r _dropped; do
    [ -n "$_dropped" ] || continue
    rm -f "$TARGET_DIR$_dropped"
done < "$SCRIPT_DIR/dropped-files.list"
for _dropped in usr/lib/gobject-introspection usr/lib/libear usr/lib/libscanbuild; do
    rm -rf "${TARGET_DIR:?}/$_dropped"
done
rm -rf "${TARGET_DIR:?}"/usr/lib/python3.*/site-packages/xcbgen "${TARGET_DIR:?}"/usr/lib/python3.*/site-packages/gi
rmdir "$TARGET_DIR/etc/xdg/Xwayland-session.d" "$TARGET_DIR/usr/lib/tracker-3.0/trackertestutils" 2>/dev/null || true

# Shell scripts left in the image: /bin/sh is fnsh-sh-compact, which runs single
# commands and not scripts.
_scripts="$BINARIES_DIR/shell-scripts.txt"
find "$TARGET_DIR" -type f -perm /111 -print0 |
    xargs -0 -r awk -v target="$TARGET_DIR" 'FNR == 1 { if ($0 ~ /^#![ \t]*(\/usr)?\/bin\/(env[ \t]+)?(sh|bash|dash)([ \t]|$)/) print substr(FILENAME, length(target) + 1); nextfile }' |
    sort > "$_scripts"
if [ -s "$_scripts" ]; then
    echo "post-build: $(wc -l < "$_scripts") shell scripts left in the image:" >&2
    sed 's/^/  /' "$_scripts" >&2
fi

# RC hardening: the dev markers gate dev-only units -- /etc/atom/dev.enabled fences the
# root-vt/diag-console root shells (ConditionPathExists) and the dev toolkit;
# probe.enabled fences atom-probe. A release image must NOT ship them, or those gates are
# always-true and the root-shell backdoor is fenced only by the fragile sinit target-wants
# gap. Dev images (ATOM_BUILD unset) keep the markers; ATOM_BUILD=rc strips them, so on the
# RC `ls /etc/atom/` is empty and no root shell can land on a VT. Runs after the overlay is
# copied, so it removes what the overlay placed.
if [ "${ATOM_BUILD:-}" = "rc" ]; then
    rm -f "$TARGET_DIR/etc/atom/dev.enabled" "$TARGET_DIR/etc/atom/probe.enabled"
    if [ -f "$TARGET_DIR/etc/shadow" ]; then
        sed -i 's/^root:[^:]*:/root:!:/' "$TARGET_DIR/etc/shadow"
    fi
    rm -f "$TARGET_DIR/usr/bin/sinty-devlink" "$TARGET_DIR/usr/bin/sinty-online" "$TARGET_DIR/usr/bin/wifi" "$TARGET_DIR/usr/bin/wifi-verify" "$TARGET_DIR/usr/sbin/dropbear" "$TARGET_DIR/usr/sbin/dropbearkey"
    rm -rf "$TARGET_DIR/usr/share/atom/devlink"
    # Defense in depth: also remove the root-shell unit files AND their target.wants
    # symlinks. The dev-marker strip above already fences them via ConditionPathExists,
    # but sinit does not evaluate unit Conditions, so a lingering .wants symlink would
    # still land a root shell on a VT or serial console in the RC. Delete both so
    # the backdoor cannot boot.
    rm -f "$TARGET_DIR"/etc/systemd/system/*.target.wants/root-vt.service \
          "$TARGET_DIR"/etc/systemd/system/*.target.wants/diag-console.service \
          "$TARGET_DIR"/etc/systemd/system/*.target.wants/debug-serial.service \
          "$TARGET_DIR/etc/systemd/system/debug-serial.service" \
          "$TARGET_DIR/usr/lib/systemd/system/root-vt.service" \
          "$TARGET_DIR/usr/lib/systemd/system/diag-console.service"
    echo "[singularity] post-build: RC build -- stripped dev markers + root-shell units"
fi

# Generate /etc/ld.so.cache. The image has no runtime ldconfig, and several binaries
# (timedatectl -> libsystemd-shared, tracker extractors -> libtracker-extract) link
# private libs in non-standard dirs (/usr/lib/systemd, /usr/lib/tracker-*) with an
# empty RUNPATH; without the cache the loader cannot find them and they fail with
# "cannot open shared object file". Buildroot strips /etc/ld.so.conf.d at finalize, so
# the extra dirs are passed to ldconfig as positional arguments (relative to -r root)
# instead of via a conf file. Runs last so it indexes the final tree. Non-fatal so a
# host without ldconfig still produces an image.
LD_EXTRA_DIRS="/usr/lib/systemd /usr/lib/tracker-3.0 /usr/lib/tracker-miners-3.0"
if grep -q '^BR2_aarch64=y' "${BR2_CONFIG}" 2>/dev/null; then
    python3 "$SCRIPT_DIR/ld-cache.py" "$TARGET_DIR" aarch64 /lib /usr/lib $LD_EXTRA_DIRS \
        /usr/lib/aarch64-linux-gnu/nvidia /usr/lib/aarch64-linux-gnu/tegra-egl
elif command -v ldconfig >/dev/null 2>&1; then
    ldconfig -r "$TARGET_DIR" $LD_EXTRA_DIRS 2>/dev/null || true
    echo "[singularity] post-build: generated /etc/ld.so.cache (with systemd + tracker dirs)"
fi
_needed_dirs="$LD_EXTRA_DIRS"
if grep -q '^BR2_aarch64=y' "${BR2_CONFIG}" 2>/dev/null; then
    _needed_dirs="$_needed_dirs /usr/lib/aarch64-linux-gnu/nvidia /usr/lib/aarch64-linux-gnu/tegra-egl"
fi
python3 "$SCRIPT_DIR/check-needed-libs.py" "$TARGET_DIR" $_needed_dirs || exit 1

# Pre-build the fontconfig cache into the image. Without it every process that
# initialises fontconfig rescans all fonts at startup (measured: 2.0s for 92
# fonts), and it can never cache the result because /var/cache/fontconfig lives
# on the read-only rootfs, so the cost is paid on every boot rather than once.
# The host fc-cache comes from the same buildroot, so the cache format matches
# the target's fontconfig. Non-fatal: a host without it still produces an image.
FC_CACHE_BIN="${HOST_DIR}/bin/fc-cache"
if [ -x "$FC_CACHE_BIN" ] && [ -r "${TARGET_DIR}/etc/fonts/fonts.conf" ]; then
    FONTCONFIG_FILE="${TARGET_DIR}/etc/fonts/fonts.conf" \
        "$FC_CACHE_BIN" -y "$TARGET_DIR" -f >/dev/null 2>&1 || true
    # -y prefixes every path with the sysroot, including the host fc-cache's own
    # built-in cache dir, which leaves a mirror of $HOST_DIR inside the target.
    # Remove exactly that mirror and prune only the empty parents it created, so
    # real target dirs (notably /home/sinty from the users table) are untouched.
    FC_MIRROR="${TARGET_DIR}${HOST_DIR}"
    if [ -d "$FC_MIRROR" ]; then
        rm -rf "$FC_MIRROR"
        rmdir -p --ignore-fail-on-non-empty "$(dirname "$FC_MIRROR")" 2>/dev/null || true
    fi
    echo "[singularity] post-build: fontconfig cache pre-built ($(ls "${TARGET_DIR}/var/cache/fontconfig" 2>/dev/null | wc -l) files)"
fi

# Pre-build the GTK icon caches, same class of problem as the fontconfig cache
# above: a theme without icon-theme.cache is rescanned by every GTK process at
# startup, and the rootfs is read-only so the result is never persisted, making
# it a per-boot cost forever. Adwaita ships one; hicolor (4MB) and Singularity
# do not. Non-fatal per theme so a malformed theme cannot break the image.
GTK_ICON_CACHE_BIN="${HOST_DIR}/bin/gtk-update-icon-cache"
if [ -x "$GTK_ICON_CACHE_BIN" ]; then
    for _theme in "${TARGET_DIR}"/usr/share/icons/*/; do
        [ -f "${_theme}index.theme" ] || continue
        "$GTK_ICON_CACHE_BIN" -f -q -t "$_theme" >/dev/null 2>&1 || true
    done
    echo "[singularity] post-build: GTK icon caches pre-built ($(find "${TARGET_DIR}/usr/share/icons" -name icon-theme.cache 2>/dev/null | wc -l) themes)"
fi

# Drop firmware and modules the shipped system cannot use (NVIDIA, orphaned
# kernel modules, hardware predating the TPM/Secure Boot requirement). This is a
# post-build filter rather than a .config change so nothing has to be rebuilt and
# every cut is reversible in trim-image.sh. Non-fatal so a stale tree cannot break
# the image.
_TRIM="$(dirname "$0")/trim-image.sh"
[ -x "$_TRIM" ] && "$_TRIM" "$TARGET_DIR" || true

# De-systemd: the stock systemd timedatectl refuses to run without systemd as
# PID 1 ("System has not been booted with systemd"). Replace it with the native
# sinty-timedate drop-in (package sinty-timedate installs /usr/bin/sinty-timedate).
# Wired here, at the end, so it wins regardless of package build order.
if [ -x "$TARGET_DIR/usr/bin/sinty-timedate" ]; then
    rm -f "$TARGET_DIR/usr/bin/timedatectl"
    ln -sf sinty-timedate "$TARGET_DIR/usr/bin/timedatectl"
    echo "[singularity] post-build: timedatectl -> sinty-timedate (de-systemd)"
fi
if [ -x "$TARGET_DIR/usr/bin/sinty-hostname" ]; then
    rm -f "$TARGET_DIR/usr/bin/hostnamectl"
    ln -sf sinty-hostname "$TARGET_DIR/usr/bin/hostnamectl"
    echo "[singularity] post-build: hostnamectl -> sinty-hostname (de-systemd)"
fi
if [ -x "$TARGET_DIR/usr/bin/sinty-locale" ]; then
    rm -f "$TARGET_DIR/usr/bin/localectl"
    ln -sf sinty-locale "$TARGET_DIR/usr/bin/localectl"
    echo "[singularity] post-build: localectl -> sinty-locale (de-systemd)"
fi

if [ -x "$TARGET_DIR/usr/libexec/sxid" ]; then
    install -m 0755 "$STAGING_DIR/usr/bin/glib-compile-schemas" "$TARGET_DIR/usr/bin/glib-compile-schemas"
fi

FW="$TARGET_DIR/usr/lib/sinty-framework"
mkdir -p "$FW/girepository-1.0"
for _so in libsingularity.so.0 libsingularity-system.so.1 libsit-1.so.2; do
    _real="$(readlink -f "$TARGET_DIR/usr/lib/$_so")"
    [ -f "$_real" ] || _real="$FW/$_so"
    if [ ! -f "$_real" ]; then
        echo "post-build: framework library $_so is missing" >&2
        exit 1
    fi
    [ "$_real" = "$FW/$_so" ] || mv -f "$_real" "$FW/$_so"
    rm -f "$TARGET_DIR/usr/lib/$_so"
    ln -s "sinty-framework/$_so" "$TARGET_DIR/usr/lib/$_so"
done
for _t in Singularity-1.0 Sit-1 SitWayland-1; do
    _f="$TARGET_DIR/usr/lib/girepository-1.0/$_t.typelib"
    if [ -f "$_f" ] && [ ! -L "$_f" ]; then
        mv -f "$_f" "$FW/girepository-1.0/$_t.typelib"
        ln -s "../sinty-framework/girepository-1.0/$_t.typelib" "$_f"
    fi
done
_build="$(cat "$SCRIPT_DIR/../release/product-build")"
_letter="$(printf '%s' "$_build" | cut -c3)"
_index=$(( $(printf '%d' "'$_letter") - 65 ))
_seq="$(printf '%s' "${_build#??[A-Z]}" | sed 's/^0*//')"
printf '%d\n' "$(( ${_build%%[A-Z]*} * 1000000 + _index * 10000 + ${_seq:-0} ))" > "$FW/.overlay-version"
echo "[singularity] post-build: framework in /usr/lib/sinty-framework, version $(cat "$FW/.overlay-version")"

# Build diagnostics may retain host source paths even after stripping. Replace
# them with equal-length canonical prefixes so ELF offsets and bytecode layouts
# remain unchanged, then fail if any original prefix survived.
python3 "$(dirname "$0")/scrub-build-paths.py" \
    "$TARGET_DIR" "$(dirname "$TARGET_DIR")" "$(cd "$(dirname "$0")/.." && pwd)" "$HOME"

python3 "$(dirname "$0")/check-framework-symbols.py" "$TARGET_DIR" || exit 1
python3 "$(dirname "$0")/check-exec-paths.py" "$TARGET_DIR" || exit 1
python3 "$(dirname "$0")/check-toolkit-mix.py" "$TARGET_DIR" || exit 1
_loaders="$TARGET_DIR/usr/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"
if ! grep -q '"image/svg+xml"' "$_loaders"; then
    echo "post-build: no SVG loader in the gdk-pixbuf loaders.cache" >&2
    exit 1
fi
if [ -e "$TARGET_DIR/usr/lib/libiride.so" ]; then
    if ! grep -q '"application/vnd.sinty.iride"' "$_loaders"; then
        echo "post-build: no Iride loader in the gdk-pixbuf loaders.cache" >&2
        exit 1
    fi
    if ! grep -q 'application/vnd.sinty.iride' "$TARGET_DIR/usr/share/mime/globs2"; then
        echo "post-build: the MIME database does not know Iride files" >&2
        exit 1
    fi
fi
for _module in $(sed -n 's,^"\(/[^"]*\.so\)".*,\1,p' "$_loaders"); do
    if [ ! -f "$TARGET_DIR$_module" ]; then
        echo "post-build: loaders.cache lists $_module, which is not in the image" >&2
        exit 1
    fi
done
python3 "$(dirname "$0")/check-icon-rendering.py" "$HOST_DIR/bin/rsvg-convert" "$TARGET_DIR" || exit 1

_rc="$TARGET_DIR/usr/share/singularity/labwc-locked/rc.xml"
_checked=0
for _src in "$BUILD_DIR"/singularity-shell-*/shell/src/core/shortcutmanager.fn; do
    [ -f "$_src" ] || continue
    _joined=$(tr '\n' ' ' < "$_src")
    _registered=$(printf '%s\n' "$_joined" |
        grep -oE 'self\.registerShortcut\("[^"]*",[[:space:]]*"[^"]*",[[:space:]]*"[^"]*",[[:space:]]*"[a-z_]+"' |
        sed -E 's/.*"([a-z_]+)"$/\1/')
    _calls=$(grep -c 'self\.registerShortcut("' "$_src")
    if [ "$(printf '%s\n' "$_registered" | grep -c .)" != "$_calls" ]; then
        echo "post-build: could not read every shortcut registration from $_src" >&2
        exit 1
    fi
    _bound=$(printf '%s\n' "$_joined" | sed 's/xml = xml +/\n/g' | grep '<keybind ' |
        grep -oE 'dbusShorts \+[[:space:]]+" [a-z_]+</command>' | sed -E 's/.*" ([a-z_]+)<.*/\1/')
    _actions=$(printf '%s\n%s\n' "$_registered" "$_bound" | sort -u)
    if [ -z "$_actions" ]; then
        echo "post-build: could not read Foundation shortcut actions from $_src" >&2
        exit 1
    fi
    _missing=""
    for _action in $_actions; do
        case "$_action" in
            switch_input_method) continue ;;
            toggle_fullscreen) grep -q '"ToggleFullscreen"' "$_rc" && continue ;;
        esac
        grep -q "singularity-shortcut $_action<" "$_rc" || _missing="$_missing $_action"
    done
    if [ -n "$_missing" ]; then
        echo "post-build: shortcuts registered by the shell but not bound in labwc-locked:$_missing" >&2
        exit 1
    fi
    _checked=1
done
if [ "$_checked" = 0 ]; then
    echo "post-build: no singularity-shell source to check labwc-locked shortcuts against" >&2
    exit 1
fi
