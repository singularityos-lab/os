################################################################################
#
# singularity-leafs
#
################################################################################

SINGULARITY_LEAFS_VERSION = f7689345e019cb090f62bf48aa9a6f0bdef69d24
SINGULARITY_LEAFS_SITE = $(call github,singularityos-lab,singularity-leafs,$(SINGULARITY_LEAFS_VERSION))
SINGULARITY_LEAFS_LICENSE = GPL-3.0+
SINGULARITY_LEAFS_LICENSE_FILES = LICENSE
SINGULARITY_LEAFS_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit libsecret

SINGULARITY_LEAFS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_LEAFS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-leafs,singularity-leafs)
endef
SINGULARITY_LEAFS_PRE_CONFIGURE_HOOKS += SINGULARITY_LEAFS_BUILD_FOUNDATION

SINGULARITY_LEAFS_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-leafs

$(eval $(meson-package))
