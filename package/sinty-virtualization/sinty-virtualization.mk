################################################################################
#
# sinty-virtualization
#
################################################################################

SINTY_VIRTUALIZATION_VERSION = 5fc9f2531e7c9db4a43ffa5b51f4554c5fd24e16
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
