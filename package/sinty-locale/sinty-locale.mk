################################################################################
#
# sinty-locale
#
################################################################################

SINTY_LOCALE_VERSION = e532709bab6cc666734a1e50865134c7b1fb83e6
SINTY_LOCALE_SITE = $(call github,singularityos-lab,sinty-locale,$(SINTY_LOCALE_VERSION))
SINTY_LOCALE_LICENSE = GPL-3.0-only
SINTY_LOCALE_LICENSE_FILES = LICENSE
SINTY_LOCALE_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_LOCALE_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		-o $(@D)/sinty-localed
	cd $(@D)/cli && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		-o $(@D)/sinty-locale
endef

define SINTY_LOCALE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-locale $(TARGET_DIR)/usr/bin/sinty-locale
	$(INSTALL) -D -m 0755 $(@D)/sinty-localed $(TARGET_DIR)/usr/libexec/sinty-localed
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-localed.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-localed.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.locale1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.locale1.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.locale1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/org.freedesktop.locale1.conf
endef

$(eval $(generic-package))
