################################################################################
#
# sinty-live
#
################################################################################

SINTY_LIVE_VERSION = local
SINTY_LIVE_SITE = $(BR2_EXTERNAL_SINGULARITY_PATH)/package/sinty-live/src
SINTY_LIVE_SITE_METHOD = local
SINTY_LIVE_LICENSE = GPL-3.0-only
SINTY_LIVE_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_LIVE_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-live
endef

define SINTY_LIVE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-live $(TARGET_DIR)/usr/libexec/sinty-live
	mkdir -p $(TARGET_DIR)/usr/lib/atomloops/live.d
	ln -sf ../../../libexec/sinty-live $(TARGET_DIR)/usr/lib/atomloops/live.d/50-sinty
endef

$(eval $(generic-package))
