################################################################################
#
# singularity-tour
#
################################################################################

SINGULARITY_TOUR_VERSION = d3e926c795b688f215e06a4bc3b47274306c359f
SINGULARITY_TOUR_SITE = $(call github,singularityos-lab,singularity-tour,$(SINGULARITY_TOUR_VERSION))
SINGULARITY_TOUR_LICENSE = GPL-3.0+
SINGULARITY_TOUR_LICENSE_FILES = LICENSE
SINGULARITY_TOUR_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit pango

SINGULARITY_TOUR_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_TOUR_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-tour,singularity-tour)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-tour-widget.so)
endef
SINGULARITY_TOUR_PRE_CONFIGURE_HOOKS += SINGULARITY_TOUR_BUILD_FOUNDATION

SINGULARITY_TOUR_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-tour \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-tour-widget.so

$(eval $(meson-package))
