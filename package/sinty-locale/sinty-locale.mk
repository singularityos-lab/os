################################################################################
#
# sinty-locale
#
################################################################################

SINTY_LOCALE_VERSION = 271267e60e670de1e0101c926180e385f44b99de
SINTY_LOCALE_SITE = $(call github,singularityos-lab,sinty-locale,$(SINTY_LOCALE_VERSION))
SINTY_LOCALE_LICENSE = GPL-3.0-only
SINTY_LOCALE_LICENSE_FILES = LICENSE
SINTY_LOCALE_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_LOCALE_BUILD_CMDS
	cd $(@D)/sinty-localed && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-localed
	cd $(@D)/sinty-locale && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-locale
endef

define SINTY_LOCALE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-locale $(TARGET_DIR)/usr/bin/sinty-locale
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-localed $(TARGET_DIR)/usr/libexec/sinty-localed
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-localed.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-localed.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.locale1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.locale1.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.locale1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/org.freedesktop.locale1.conf
endef

$(eval $(generic-package))
