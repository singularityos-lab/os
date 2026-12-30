################################################################################
#
# singularity-characters
#
################################################################################

SINGULARITY_CHARACTERS_VERSION = d47a3547c235971673c979378b284733e4c84af8
SINGULARITY_CHARACTERS_SITE = $(call github,singularityos-lab,singularity-characters,$(SINGULARITY_CHARACTERS_VERSION))
SINGULARITY_CHARACTERS_LICENSE = GPL-3.0+
SINGULARITY_CHARACTERS_LICENSE_FILES = LICENSE
SINGULARITY_CHARACTERS_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_CHARACTERS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_CHARACTERS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-characters,singularity-characters)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-characters-widget.so)
endef
SINGULARITY_CHARACTERS_PRE_CONFIGURE_HOOKS += SINGULARITY_CHARACTERS_BUILD_FOUNDATION

SINGULARITY_CHARACTERS_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-characters \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-characters-widget.so

$(eval $(meson-package))
