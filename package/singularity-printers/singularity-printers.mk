################################################################################
#
# singularity-printers
#
################################################################################

SINGULARITY_PRINTERS_VERSION = cf54ab418b6d91241f61c0fd93a8b50b6a2b3a2f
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
