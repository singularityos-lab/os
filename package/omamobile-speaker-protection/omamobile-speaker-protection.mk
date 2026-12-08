################################################################################
#
# omamobile-speaker-protection
#
################################################################################

OMAMOBILE_SPEAKER_PROTECTION_VERSION = local
OMAMOBILE_SPEAKER_PROTECTION_SITE = $(BR2_EXTERNAL_SINGULARITY_PATH)/package/omamobile-speaker-protection/src
OMAMOBILE_SPEAKER_PROTECTION_SITE_METHOD = local
OMAMOBILE_SPEAKER_PROTECTION_LICENSE = MIT
OMAMOBILE_SPEAKER_PROTECTION_LICENSE_FILES = LICENSE
OMAMOBILE_SPEAKER_PROTECTION_DEPENDENCIES = host-foundation host-foundation-build

ifeq ($(BR2_PACKAGE_OMAMOBILE_AUDIO),y)
OMAMOBILE_SPEAKER_PROTECTION_DEPENDENCIES += omamobile-audio
endif

define OMAMOBILE_SPEAKER_PROTECTION_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) -o $(@D)/omamobile-speaker-protection
endef

define OMAMOBILE_SPEAKER_PROTECTION_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/omamobile-speaker-protection \
		$(TARGET_DIR)/usr/bin/omamobile-speaker-protection
endef

$(eval $(generic-package))
