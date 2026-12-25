################################################################################
#
# singularity-printers
#
################################################################################

SINGULARITY_PRINTERS_VERSION = 7ad230af44c5027b41f2c216bb9425ec7c6e35ae
SINGULARITY_PRINTERS_SITE = $(call github,singularityos-lab,singularity-printers,$(SINGULARITY_PRINTERS_VERSION))
SINGULARITY_PRINTERS_LICENSE = GPL-3.0+
SINGULARITY_PRINTERS_LICENSE_FILES = LICENSE
SINGULARITY_PRINTERS_DEPENDENCIES = host-pkgconf host-gettext \
	singularity-toolkit

SINGULARITY_PRINTERS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_PRINTERS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-printers,singularity-printers)
endef
SINGULARITY_PRINTERS_PRE_CONFIGURE_HOOKS += SINGULARITY_PRINTERS_BUILD_FOUNDATION

SINGULARITY_PRINTERS_CONF_OPTS = -Dfoundation_binary=$(@D)/build-foundation/singularity-printers

$(eval $(meson-package))
