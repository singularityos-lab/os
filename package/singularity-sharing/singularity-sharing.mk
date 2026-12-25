################################################################################
#
# singularity-sharing
#
################################################################################

SINGULARITY_SHARING_VERSION = 526105ce0fa093e88a86e870bbc4928a865d1054
SINGULARITY_SHARING_SITE = $(call github,singularityos-lab,singularity-sharing,$(SINGULARITY_SHARING_VERSION))
SINGULARITY_SHARING_LICENSE = LGPL-2.1+
SINGULARITY_SHARING_LICENSE_FILES = LICENSE
SINGULARITY_SHARING_DEPENDENCIES = host-pkgconf host-gettext \
	singularity-toolkit libsecret

SINGULARITY_SHARING_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_SHARING_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,sharing,singularity-sharing)
endef
SINGULARITY_SHARING_PRE_CONFIGURE_HOOKS += SINGULARITY_SHARING_BUILD_FOUNDATION

SINGULARITY_SHARING_CONF_OPTS = -Dfoundation_binary=$(@D)/build-foundation/singularity-sharing

$(eval $(meson-package))
