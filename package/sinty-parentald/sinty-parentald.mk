################################################################################
#
# sinty-parentald
#
################################################################################

SINTY_PARENTALD_VERSION = 58734ded48b6be4a0459e812088414de42d08b12
SINTY_PARENTALD_SITE = $(call github,singularityos-lab,sinty-parentald,$(SINTY_PARENTALD_VERSION))
SINTY_PARENTALD_LICENSE = GPL-3.0-only
SINTY_PARENTALD_LICENSE_FILES = LICENSE
SINTY_PARENTALD_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_PARENTALD_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build -o $(@D)/sinty-parentald
endef

define SINTY_PARENTALD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-parentald $(TARGET_DIR)/usr/libexec/sinty-parentald
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-parentald.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/sinty-parentald.conf
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.Parental1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/dev.sinty.Parental1.service
endef

$(eval $(generic-package))
