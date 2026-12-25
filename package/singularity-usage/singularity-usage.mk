################################################################################
#
# singularity-usage
#
################################################################################

SINGULARITY_USAGE_VERSION = e20abf0cd54c5d3d05f5ba8116e410f5a51346f6
SINGULARITY_USAGE_SITE = $(call github,singularityos-lab,singularity-usage,$(SINGULARITY_USAGE_VERSION))
SINGULARITY_USAGE_LICENSE = GPL-3.0+
SINGULARITY_USAGE_LICENSE_FILES = LICENSE
SINGULARITY_USAGE_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_USAGE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_USAGE_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-usage,singularity-usage)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-usage-widget.so)
endef
SINGULARITY_USAGE_PRE_CONFIGURE_HOOKS += SINGULARITY_USAGE_BUILD_FOUNDATION

SINGULARITY_USAGE_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-usage \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-usage-widget.so

$(eval $(meson-package))
