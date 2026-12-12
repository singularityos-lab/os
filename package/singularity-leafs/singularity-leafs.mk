################################################################################
#
# singularity-leafs
#
################################################################################

SINGULARITY_LEAFS_VERSION = 3ddbdde3ca1b2499a8746700a25892fffbb0eda6
SINGULARITY_LEAFS_SITE = $(call github,singularityos-lab,singularity-leafs,$(SINGULARITY_LEAFS_VERSION))
SINGULARITY_LEAFS_LICENSE = GPL-3.0+
SINGULARITY_LEAFS_LICENSE_FILES = LICENSE
SINGULARITY_LEAFS_DEPENDENCIES = host-foundation host-foundation-build host-pkgconf \
	host-gettext host-iride libsingularity sit libsecret

SINGULARITY_LEAFS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_LEAFS_BUILD_FOUNDATION
	cd $(@D)/foundation && $(FOUNDATION_TARGET_ENV) FOUNDATION_REPORT_MEMORY=1 \
		$(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build-foundation/singularity-leafs
endef
SINGULARITY_LEAFS_PRE_CONFIGURE_HOOKS += SINGULARITY_LEAFS_BUILD_FOUNDATION

SINGULARITY_LEAFS_CONF_OPTS += -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-leafs

$(eval $(meson-package))
