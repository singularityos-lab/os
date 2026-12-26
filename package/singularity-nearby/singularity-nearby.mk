################################################################################
#
# singularity-nearby
#
################################################################################

SINGULARITY_NEARBY_VERSION = c6c88925ef91d1d5da0371e137ae50750413f4fb
SINGULARITY_NEARBY_SITE = $(call github,singularityos-lab,singularity-nearby,$(SINGULARITY_NEARBY_VERSION))
SINGULARITY_NEARBY_LICENSE = GPL-3.0+
SINGULARITY_NEARBY_LICENSE_FILES = LICENSE
SINGULARITY_NEARBY_DEPENDENCIES = host-pkgconf host-gettext singularity-toolkit \
	gnutls

SINGULARITY_NEARBY_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_NEARBY_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,nearby,singularity-nearby)
endef
SINGULARITY_NEARBY_PRE_CONFIGURE_HOOKS += SINGULARITY_NEARBY_BUILD_FOUNDATION

SINGULARITY_NEARBY_CONF_OPTS = -Dfoundation_binary=$(@D)/build-foundation/singularity-nearby

$(eval $(meson-package))
