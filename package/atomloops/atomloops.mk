################################################################################
#
# atomloops
#
################################################################################

ATOMLOOPS_VERSION = 7988f0269a8d8fd0a3f5fa83c5d891626b3bc9af
ATOMLOOPS_SITE = $(call github,mirkobrombin,AtomLoops,$(ATOMLOOPS_VERSION))
ATOMLOOPS_LICENSE = GPL-3.0-only
ATOMLOOPS_LICENSE_FILES = LICENSE
ATOMLOOPS_DEPENDENCIES = host-foundation host-foundation-build openssl
ATOMLOOPS_PROGRAMS = atomd updated fw-verify sealedlogd

define ATOMLOOPS_BUILD_PROGRAM
	cd $(@D)/$(1) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link ssl --link crypto -o $(@D)/build/$(1)

endef

# The sources carry a placeholder key: the update service of this image trusts
# root.pub, the same key as /etc/atom-fw-root.pub.
define ATOMLOOPS_BUILD_CMDS
	key=$$(od -An -v -tx1 $(ATOMLOOPS_PKGDIR)/root.pub | tr -d ' \n'); \
		test $${#key} = 64 && \
		sed -i -E "s/\"[0-9a-f]{64}\"/\"$$key\"/" $(@D)/updated/src/rootkey.fn && \
		grep -q "\"$$key\"" $(@D)/updated/src/rootkey.fn
	$(foreach program,$(ATOMLOOPS_PROGRAMS),$(call ATOMLOOPS_BUILD_PROGRAM,$(program)))
endef

# atomd + updated -> /usr/libexec; the image's channels, policy and portable-mode
# rule come from /usr/share/atomloops/*.args in the rootfs overlay. fw-verify -> /usr/bin
# (firmware device-aware check + diagnostics). root.pub -> /etc/atom-fw-root.pub
# is this image's trust root; package.sh bakes the same key into the initramfs.
define ATOMLOOPS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/atomd $(TARGET_DIR)/usr/libexec/atomd
	$(INSTALL) -D -m 0755 $(@D)/build/updated $(TARGET_DIR)/usr/libexec/updated
	$(INSTALL) -D -m 0755 $(@D)/build/fw-verify $(TARGET_DIR)/usr/bin/fw-verify
	$(INSTALL) -D -m 0755 $(@D)/build/sealedlogd $(TARGET_DIR)/usr/libexec/sealedlogd
	ln -sf ../libexec/sealedlogd $(TARGET_DIR)/usr/bin/sealedlogd
	$(INSTALL) -D -m 0644 $(ATOMLOOPS_PKGDIR)/root.pub $(TARGET_DIR)/etc/atom-fw-root.pub
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated.service $(TARGET_DIR)/usr/lib/systemd/system/updated.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated-check.service $(TARGET_DIR)/usr/lib/systemd/system/updated-check.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated-check.timer $(TARGET_DIR)/usr/lib/systemd/system/updated-check.timer
	$(INSTALL) -D -m 0644 $(@D)/packaging/updated-sync-kernel.service $(TARGET_DIR)/usr/lib/systemd/system/updated-sync-kernel.service
endef

$(eval $(generic-package))
