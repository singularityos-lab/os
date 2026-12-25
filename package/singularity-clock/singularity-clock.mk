################################################################################
#
# singularity-clock
#
################################################################################

SINGULARITY_CLOCK_VERSION = bc62ea63fda972cc752b587a64d1ebbb4f4b4959
SINGULARITY_CLOCK_SITE = $(call github,singularityos-lab,singularity-clock,$(SINGULARITY_CLOCK_VERSION))
SINGULARITY_CLOCK_LICENSE = GPL-3.0+
SINGULARITY_CLOCK_LICENSE_FILES = LICENSE
SINGULARITY_CLOCK_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_CLOCK_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_CLOCK_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-clock,singularity-clock)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-clock-widget.so)
endef
SINGULARITY_CLOCK_PRE_CONFIGURE_HOOKS += SINGULARITY_CLOCK_BUILD_FOUNDATION

SINGULARITY_CLOCK_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-clock \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-clock-widget.so

$(eval $(meson-package))
