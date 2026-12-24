################################################################################
#
# sinty-virtualization
#
################################################################################

SINTY_VIRTUALIZATION_VERSION = 32cab1cba8b19b25ea46a8d0758e51c966611102
SINTY_VIRTUALIZATION_SITE = $(call github,singularityos-lab,sinty-virtualization,$(SINTY_VIRTUALIZATION_VERSION))
SINTY_VIRTUALIZATION_LICENSE = GPL-3.0-only
SINTY_VIRTUALIZATION_LICENSE_FILES = LICENSE
SINTY_VIRTUALIZATION_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_VIRTUALIZATION_BUILD_CMDS
	cd $(@D)/sinty-virtualization && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-virtualization
endef

define SINTY_VIRTUALIZATION_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-virtualization $(TARGET_DIR)/usr/bin/sinty-virtualization
endef

$(eval $(generic-package))
