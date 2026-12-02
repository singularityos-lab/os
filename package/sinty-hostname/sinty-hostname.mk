################################################################################
#
# sinty-hostname
#
################################################################################

SINTY_HOSTNAME_VERSION = 84b5d7d77209c1d9b60536b9999d74e50c1434ea
SINTY_HOSTNAME_SITE = $(call github,singularityos-lab,sinty-hostname,$(SINTY_HOSTNAME_VERSION))
SINTY_HOSTNAME_LICENSE = GPL-3.0-only
SINTY_HOSTNAME_LICENSE_FILES = LICENSE
SINTY_HOSTNAME_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_HOSTNAME_BUILD_CMDS
	cd $(@D)/sinty-hostnamed && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-hostnamed
	cd $(@D)/sinty-hostname && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-hostname
endef

define SINTY_HOSTNAME_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-hostname $(TARGET_DIR)/usr/bin/sinty-hostname
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-hostnamed $(TARGET_DIR)/usr/libexec/sinty-hostnamed
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-hostnamed.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-hostnamed.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.hostname1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.hostname1.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.hostname1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/org.freedesktop.hostname1.conf
endef

$(eval $(generic-package))
