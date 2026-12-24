################################################################################
#
# singularity-logs
#
################################################################################

SINGULARITY_LOGS_VERSION = 7f14652a1c6ffbb602c593a37ad1d8ffd1efe43e
SINGULARITY_LOGS_SITE = $(call github,singularityos-lab,singularity-logs,$(SINGULARITY_LOGS_VERSION))
SINGULARITY_LOGS_LICENSE = GPL-3.0+
SINGULARITY_LOGS_LICENSE_FILES = LICENSE
SINGULARITY_LOGS_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_LOGS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_LOGS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-logs,singularity-logs)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-logs-widget.so)
endef
SINGULARITY_LOGS_PRE_CONFIGURE_HOOKS += SINGULARITY_LOGS_BUILD_FOUNDATION

SINGULARITY_LOGS_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-logs \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-logs-widget.so

$(eval $(meson-package))
