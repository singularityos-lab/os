################################################################################
#
# foundation-coreutils
#
################################################################################

FOUNDATION_COREUTILS_VERSION = 7aca230fe305305451f5339465f648b3a4c61d5d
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

FOUNDATION_COREUTILS_FCC_DIR = $(TARGET_DIR)/usr/share/ModemManager/fcc-unlock.available.d
FOUNDATION_COREUTILS_FCC_UNLOCK = 105b 1199 14c3 2c7c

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
	for method in $(FOUNDATION_COREUTILS_FCC_UNLOCK); do \
		if [ -f $(FOUNDATION_COREUTILS_FCC_DIR)/$$method ]; then \
			ln -sf /usr/bin/foundation-coreutils $(FOUNDATION_COREUTILS_FCC_DIR)/$$method; \
		fi; \
	done
endef
FOUNDATION_COREUTILS_TARGET_FINALIZE_HOOKS += FOUNDATION_COREUTILS_REPLACE_SCRIPTS

$(eval $(generic-package))
