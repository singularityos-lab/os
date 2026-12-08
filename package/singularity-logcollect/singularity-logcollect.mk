################################################################################
#
# singularity-logcollect
#
################################################################################

SINGULARITY_LOGCOLLECT_VERSION = local
SINGULARITY_LOGCOLLECT_SITE = $(BR2_EXTERNAL_SINGULARITY_PATH)/package/singularity-logcollect/src
SINGULARITY_LOGCOLLECT_SITE_METHOD = local
SINGULARITY_LOGCOLLECT_LICENSE = GPL-3.0-only
SINGULARITY_LOGCOLLECT_DEPENDENCIES = host-foundation host-foundation-build

define SINGULARITY_LOGCOLLECT_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/singularity-logcollect
endef

define SINGULARITY_LOGCOLLECT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/singularity-logcollect \
		$(TARGET_DIR)/usr/bin/singularity-logcollect
endef

$(eval $(generic-package))
