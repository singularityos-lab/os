################################################################################
#
# atomloops
#
################################################################################

# SITE=local: build the Atom Loops OTA daemons from the local AtomLoops repo.
# buildroot-build/local.mk _OVERRIDE_SRCDIR supersedes this for dev builds.
ATOMLOOPS_VERSION = 057bf94b9468474fcc98f5614b02c66c9ff56cff
ATOMLOOPS_SITE = $(call github,mirkobrombin,AtomLoops,$(ATOMLOOPS_VERSION))
ATOMLOOPS_LICENSE = GPL-3.0-only
ATOMLOOPS_LICENSE_FILES = LICENSE

ATOMLOOPS_GOMOD = github.com/mirkobrombin/atomloops
# All AtomLoops binaries are pure-Go (no cgo): build them static, like fw-verify
# already is for the initramfs.
ATOMLOOPS_GO_ENV = CGO_ENABLED=0
ATOMLOOPS_BUILD_TARGETS = cmd/atomd cmd/updated cmd/fw-verify cmd/sealedlogd

# buildroot's golang-package builds offline with -mod=vendor + GOPROXY=off, but the
# AtomLoops source ships no vendor/ dir. Populate one in the rsync'd build tree (NOT the
# source) with Buildroot's host go, whose module cache already holds the single dependency,
# so the offline cross-build finds it. Runs before the Buildroot go build.
define ATOMLOOPS_GO_VENDOR
	cd $(@D) && env -u GOFLAGS GOPROXY=https://proxy.golang.org,direct GOTOOLCHAIN=local $(HOST_DIR)/bin/go mod vendor
endef
ATOMLOOPS_PRE_BUILD_HOOKS += ATOMLOOPS_GO_VENDOR

# Engine ships a placeholder root.pub; inject this image's trust root into the updated
# embed before the go build (same key as /etc/atom-fw-root.pub).
define ATOMLOOPS_INJECT_ROOT
	cp $(ATOMLOOPS_PKGDIR)/root.pub $(@D)/cmd/updated/root.pub
endef
ATOMLOOPS_PRE_BUILD_HOOKS += ATOMLOOPS_INJECT_ROOT

# atomd + updated -> /usr/libexec; the image's channels, policy and portable-mode
# rule come from /usr/share/atomloops/*.args in the rootfs overlay. fw-verify -> /usr/bin
# (firmware-probe device-aware check + diagnostics). root.pub -> /etc/atom-fw-root.pub
# is this image's trust root; package.sh bakes the same key into the initramfs.
define ATOMLOOPS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/bin/atomd     $(TARGET_DIR)/usr/libexec/atomd
	$(INSTALL) -D -m 0755 $(@D)/bin/updated   $(TARGET_DIR)/usr/libexec/updated
	$(INSTALL) -D -m 0755 $(@D)/bin/fw-verify $(TARGET_DIR)/usr/bin/fw-verify
	$(INSTALL) -D -m 0755 $(@D)/bin/sealedlogd $(TARGET_DIR)/usr/libexec/sealedlogd
	ln -sf ../libexec/sealedlogd $(TARGET_DIR)/usr/bin/sealedlogd
	$(INSTALL) -D -m 0644 $(ATOMLOOPS_PKGDIR)/root.pub $(TARGET_DIR)/etc/atom-fw-root.pub
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated.service $(TARGET_DIR)/usr/lib/systemd/system/updated.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated-check.service $(TARGET_DIR)/usr/lib/systemd/system/updated-check.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated-check.timer $(TARGET_DIR)/usr/lib/systemd/system/updated-check.timer
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated-sync-kernel.service $(TARGET_DIR)/usr/lib/systemd/system/updated-sync-kernel.service
endef

$(eval $(golang-package))
