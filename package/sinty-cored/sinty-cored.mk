################################################################################
#
# sinty-cored
#
################################################################################

SINTY_CORED_VERSION = c5fdf1fe4a50bf25b0d61740b0b54390bfde9a1c
SINTY_CORED_SITE = $(call github,singularityos-lab,sinty-cored,$(SINTY_CORED_VERSION))
SINTY_CORED_LICENSE = GPL-3.0-only
SINTY_CORED_LICENSE_FILES = LICENSE
SINTY_CORED_DEPENDENCIES = host-foundation host-foundation-build libsingularity openssl sinty-crypto sinty-keyd zlib

define SINTY_CORED_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/sinty-cored
	cd $(@D)/screen && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/sinty-screen
	$(TARGET_CC) $(TARGET_CFLAGS) -O2 -Wall -o $(@D)/sinty-v4l2-proxy \
		$(@D)/proxy/sinty-v4l2-proxy.c $(TARGET_LDFLAGS) -ldl
endef

define SINTY_CORED_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-cored $(TARGET_DIR)/usr/libexec/sinty-cored
	$(INSTALL) -D -m 0755 $(@D)/sinty-screen $(TARGET_DIR)/usr/bin/sinty-screen
	$(INSTALL) -D -m 0755 $(@D)/sinty-v4l2-proxy $(TARGET_DIR)/usr/libexec/sinty-v4l2-proxy
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-cored.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-cored.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-screen.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-screen.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-cored.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/sinty-cored.conf
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-core.firewall.json $(TARGET_DIR)/usr/share/sinty-firewalld/services/sinty-core.json
endef

$(eval $(generic-package))
