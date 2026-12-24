################################################################################
#
# singularity-help
#
################################################################################

SINGULARITY_HELP_VERSION = 1be0c45fd4c7734fdcf2c3e12c4da0afc6ea40fa
SINGULARITY_HELP_SITE = $(call github,singularityos-lab,singularity-help,$(SINGULARITY_HELP_VERSION))
SINGULARITY_HELP_LICENSE = GPL-3.0+
SINGULARITY_HELP_LICENSE_FILES = LICENSE
SINGULARITY_HELP_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit libxml2 pango

SINGULARITY_HELP_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_HELP_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-help,singularity-help)
endef
SINGULARITY_HELP_PRE_CONFIGURE_HOOKS += SINGULARITY_HELP_BUILD_FOUNDATION

SINGULARITY_HELP_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-help

$(eval $(meson-package))
