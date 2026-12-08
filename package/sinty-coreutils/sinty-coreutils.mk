################################################################################
#
# sinty-coreutils
#
################################################################################

SINTY_COREUTILS_VERSION = 8f8366338efd69283039ad78f6c3a4aa5bb02cb8
SINTY_COREUTILS_SITE = $(call github,singularityos-lab,sinty-coreutils,$(SINTY_COREUTILS_VERSION))
SINTY_COREUTILS_LICENSE = GPL-3.0-only
SINTY_COREUTILS_LICENSE_FILES = LICENSE
SINTY_COREUTILS_DEPENDENCIES = host-foundation host-foundation-build

SINTY_COREUTILS_COMMANDS = \
	zcat gunzip uncompress zcmp zdiff zgrep zegrep zfgrep zless zmore \
	bzcmp bzdiff bzgrep bzegrep bzfgrep bzless bzmore \
	xzcmp xzdiff xzgrep xzegrep xzfgrep xzless xzmore \
	lzcmp lzdiff lzgrep lzegrep lzfgrep lzless lzmore \
	zstdgrep zstdless \
	resolvconf wg-quick ssh-copy-id wcurl usb-devices xdg-user-dir \
	gamemoderun gamemodelist mangohud

SINTY_COREUTILS_FCC_DIR = $(TARGET_DIR)/usr/share/ModemManager/fcc-unlock.available.d
SINTY_COREUTILS_FCC_UNLOCK = 105b 1199 14c3 2c7c

define SINTY_COREUTILS_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-coreutils
endef

define SINTY_COREUTILS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-coreutils \
		$(TARGET_DIR)/usr/bin/sinty-coreutils
endef

define SINTY_COREUTILS_REPLACE_SCRIPTS
	rm -f $(TARGET_DIR)/usr/bin/znew $(TARGET_DIR)/usr/bin/zforce $(TARGET_DIR)/usr/bin/gzexe
	rm -rf $(TARGET_DIR)/usr/lib/resolvconf
	for command in $(SINTY_COREUTILS_COMMANDS); do \
		ln -sf sinty-coreutils $(TARGET_DIR)/usr/bin/$$command; \
	done
	for method in $(SINTY_COREUTILS_FCC_UNLOCK); do \
		if [ -f $(SINTY_COREUTILS_FCC_DIR)/$$method ]; then \
			ln -sf /usr/bin/sinty-coreutils $(SINTY_COREUTILS_FCC_DIR)/$$method; \
		fi; \
	done
endef
SINTY_COREUTILS_TARGET_FINALIZE_HOOKS += SINTY_COREUTILS_REPLACE_SCRIPTS

$(eval $(generic-package))
