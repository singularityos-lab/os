################################################################################
#
# sinty-cored
#
################################################################################

SINTY_CORED_VERSION = 3f9da5813660f6072847952060d3428e2dec9923
SINTY_CORED_SITE = $(call github,singularityos-lab,sinty-cored,$(SINTY_CORED_VERSION))
SINTY_CORED_LICENSE = GPL-3.0-only
SINTY_CORED_LICENSE_FILES = LICENSE
SINTY_CORED_DEPENDENCIES = host-foundation host-foundation-build libsingularity libva openssl sinty-crypto sinty-keyd zlib

define SINTY_CORED_BUILD_CMDS
	cd $(@D)/sinty-cored && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-cored
	cd $(@D)/sinty-screen && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-screen
	cd $(@D)/sinty-v4l2-proxy && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-v4l2-proxy
endef

define SINTY_CORED_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-cored $(TARGET_DIR)/usr/libexec/sinty-cored
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-screen $(TARGET_DIR)/usr/bin/sinty-screen
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-v4l2-proxy $(TARGET_DIR)/usr/libexec/sinty-v4l2-proxy
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-cored.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-cored.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-screen.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-screen.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-cored.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/sinty-cored.conf
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-core.firewall.json $(TARGET_DIR)/usr/share/sinty-firewalld/services/sinty-core.json
endef

$(eval $(generic-package))
