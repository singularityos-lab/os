################################################################################
#
# singularity-printers
#
################################################################################

SINGULARITY_PRINTERS_VERSION = 3d2fde3e17431e0960068bdf9088a48cbd685fed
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
