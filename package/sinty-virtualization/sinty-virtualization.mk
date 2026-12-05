################################################################################
#
# sinty-virtualization
#
################################################################################

SINTY_VIRTUALIZATION_VERSION = b0ae1d1c095aea2252390fcf331a74cc67694532
SINTY_VIRTUALIZATION_SITE = $(call github,singularityos-lab,sinty-virtualization,$(SINTY_VIRTUALIZATION_VERSION))
SINTY_VIRTUALIZATION_LICENSE = GPL-3.0-only
SINTY_VIRTUALIZATION_LICENSE_FILES = LICENSE
SINTY_VIRTUALIZATION_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_VIRTUALIZATION_BUILD_CMDS
	cd $(@D)/sinty-virtualization && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-virtualization
	cd $(@D)/sinty-apk && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-apk
endef

define SINTY_VIRTUALIZATION_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-virtualization $(TARGET_DIR)/usr/bin/sinty-virtualization
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-apk $(TARGET_DIR)/usr/bin/sinty-apk
endef

$(eval $(generic-package))
