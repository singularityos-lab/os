################################################################################
#
# sinty-devd
#
################################################################################

SINTY_DEVD_VERSION = 7811ebb301f8a078cf91104e96a9f0b04724cfba
SINTY_DEVD_SITE = $(call github,singularityos-lab,sinty-devd,$(SINTY_DEVD_VERSION))
SINTY_DEVD_LICENSE = GPL-3.0-only
SINTY_DEVD_LICENSE_FILES = LICENSE
SINTY_DEVD_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_DEVD_BUILD_CMDS
	cd $(@D)/sinty-devd && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-devd
	cd $(@D)/sinty-devadm && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-devadm
endef

define SINTY_DEVD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-devd $(TARGET_DIR)/usr/libexec/sinty-devd
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-devadm $(TARGET_DIR)/usr/bin/sinty-devadm
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-devd.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-devd.service
endef

$(eval $(generic-package))
