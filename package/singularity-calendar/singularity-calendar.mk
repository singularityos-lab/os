################################################################################
#
# singularity-calendar
#
################################################################################

SINGULARITY_CALENDAR_VERSION = 69159fb7ba0e88a4589b0bd7f1ce6cd509007402
SINGULARITY_CALENDAR_SITE = $(call github,singularityos-lab,singularity-calendar,$(SINGULARITY_CALENDAR_VERSION))
SINGULARITY_CALENDAR_LICENSE = GPL-3.0+
SINGULARITY_CALENDAR_LICENSE_FILES = LICENSE
SINGULARITY_CALENDAR_INSTALL_STAGING = YES
SINGULARITY_CALENDAR_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit gnome-online-accounts

SINGULARITY_CALENDAR_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_CALENDAR_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-calendar,singularity-calendar)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-calendar-widget.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,card,libsingularity-calendar-card.so)
endef
SINGULARITY_CALENDAR_PRE_CONFIGURE_HOOKS += SINGULARITY_CALENDAR_BUILD_FOUNDATION

SINGULARITY_CALENDAR_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-calendar \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-calendar-widget.so \
	-Dfoundation_card=$(@D)/build-foundation/libsingularity-calendar-card.so

$(eval $(meson-package))
