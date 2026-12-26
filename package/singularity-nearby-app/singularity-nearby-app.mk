################################################################################
#
# singularity-nearby-app
#
################################################################################

SINGULARITY_NEARBY_APP_VERSION = 260788400e668161d067fa5d352b4d529c4ae1dc
SINGULARITY_NEARBY_APP_SITE = $(call github,singularityos-lab,singularity-nearby-app,$(SINGULARITY_NEARBY_APP_VERSION))
SINGULARITY_NEARBY_APP_LICENSE = GPL-3.0+
SINGULARITY_NEARBY_APP_LICENSE_FILES = LICENSE
SINGULARITY_NEARBY_APP_DEPENDENCIES = host-pkgconf host-gettext \
	singularity-toolkit singularity-nearby

SINGULARITY_NEARBY_APP_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_NEARBY_APP_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-nearby-app,singularity-nearby-app)
endef
SINGULARITY_NEARBY_APP_PRE_CONFIGURE_HOOKS += SINGULARITY_NEARBY_APP_BUILD_FOUNDATION

SINGULARITY_NEARBY_APP_CONF_OPTS = -Dfoundation_binary=$(@D)/build-foundation/singularity-nearby-app

$(eval $(meson-package))
