################################################################################
#
# sinty-devd
#
################################################################################

SINTY_DEVD_VERSION = 269fd339c03b693db0ebd000d4717a2c23565acf
SINTY_DEVD_SITE = $(call github,singularityos-lab,sinty-devd,$(SINTY_DEVD_VERSION))
SINTY_DEVD_LICENSE = GPL-3.0-only
SINTY_DEVD_LICENSE_FILES = LICENSE
SINTY_DEVD_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_DEVD_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		-o $(@D)/sinty-devd
	cd $(@D)/cli && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		-o $(@D)/sinty-devadm
endef

define SINTY_DEVD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-devd $(TARGET_DIR)/usr/libexec/sinty-devd
	$(INSTALL) -D -m 0755 $(@D)/sinty-devadm $(TARGET_DIR)/usr/bin/sinty-devadm
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-devd.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-devd.service
endef

$(eval $(generic-package))
