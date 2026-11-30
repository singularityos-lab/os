################################################################################
#
# sinty-hostname
#
################################################################################

SINTY_HOSTNAME_VERSION = b056a6c4c2891d4b6c6887550b0cd5e9b5a4987f
SINTY_HOSTNAME_SITE = $(call github,singularityos-lab,sinty-hostname,$(SINTY_HOSTNAME_VERSION))
SINTY_HOSTNAME_LICENSE = GPL-3.0-only
SINTY_HOSTNAME_LICENSE_FILES = LICENSE
SINTY_HOSTNAME_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_HOSTNAME_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		-o $(@D)/sinty-hostnamed
	cd $(@D)/cli && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		-o $(@D)/sinty-hostname
endef

define SINTY_HOSTNAME_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-hostname $(TARGET_DIR)/usr/bin/sinty-hostname
	$(INSTALL) -D -m 0755 $(@D)/sinty-hostnamed $(TARGET_DIR)/usr/libexec/sinty-hostnamed
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-hostnamed.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-hostnamed.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.hostname1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.hostname1.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.hostname1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/org.freedesktop.hostname1.conf
endef

$(eval $(generic-package))
