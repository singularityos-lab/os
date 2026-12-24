################################################################################
#
# singularity-monitor
#
################################################################################

SINGULARITY_MONITOR_VERSION = 766dad6260a75e3c8495494744d2f32fd4262d89
SINGULARITY_MONITOR_SITE = $(call github,singularityos-lab,singularity-monitor,$(SINGULARITY_MONITOR_VERSION))
SINGULARITY_MONITOR_LICENSE = GPL-3.0+
SINGULARITY_MONITOR_LICENSE_FILES = LICENSE
SINGULARITY_MONITOR_INSTALL_STAGING = YES
SINGULARITY_MONITOR_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_MONITOR_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_MONITOR_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-monitor,singularity-monitor)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-monitor-widget.so)
endef
SINGULARITY_MONITOR_PRE_CONFIGURE_HOOKS += SINGULARITY_MONITOR_BUILD_FOUNDATION

SINGULARITY_MONITOR_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-monitor \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-monitor-widget.so

$(eval $(meson-package))
