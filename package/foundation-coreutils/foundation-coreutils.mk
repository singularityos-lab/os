################################################################################
#
# foundation-coreutils
#
################################################################################

FOUNDATION_COREUTILS_VERSION = b8ca2ef4847aacb003475557ad4060f5d3ecf509
FOUNDATION_COREUTILS_SITE = $(call github,mirkobrombin,foundation-coreutils,$(FOUNDATION_COREUTILS_VERSION))
FOUNDATION_COREUTILS_LICENSE = MIT or Apache-2.0
FOUNDATION_COREUTILS_LICENSE_FILES = LICENSE-MIT LICENSE-APACHE
FOUNDATION_COREUTILS_DEPENDENCIES = host-foundation host-foundation-build

FOUNDATION_COREUTILS_COMMANDS = \
	zcat gunzip uncompress zcmp zdiff zgrep zegrep zfgrep zless zmore \
	bzcmp bzdiff bzgrep bzegrep bzfgrep bzless bzmore \
	xzcmp xzdiff xzgrep xzegrep xzfgrep xzless xzmore \
	lzcmp lzdiff lzgrep lzegrep lzfgrep lzless lzmore \
	zstdgrep zstdless \
	resolvconf wg-quick ssh-copy-id wcurl usb-devices xdg-user-dir \
	gamemoderun gamemodelist mangohud

define FOUNDATION_COREUTILS_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/foundation-coreutils
endef

define FOUNDATION_COREUTILS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/foundation-coreutils \
		$(TARGET_DIR)/usr/bin/foundation-coreutils
endef

define FOUNDATION_COREUTILS_REPLACE_SCRIPTS
	rm -f $(TARGET_DIR)/usr/bin/znew $(TARGET_DIR)/usr/bin/zforce $(TARGET_DIR)/usr/bin/gzexe
	rm -rf $(TARGET_DIR)/usr/lib/resolvconf
	for command in $(FOUNDATION_COREUTILS_COMMANDS); do \
		ln -sf foundation-coreutils $(TARGET_DIR)/usr/bin/$$command; \
	done
endef
FOUNDATION_COREUTILS_TARGET_FINALIZE_HOOKS += FOUNDATION_COREUTILS_REPLACE_SCRIPTS

$(eval $(generic-package))
