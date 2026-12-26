################################################################################
#
# singularity-calculator
#
################################################################################

SINGULARITY_CALCULATOR_VERSION = 7271f6bcf6e6fa401153bf7aef57da4703e6b80f
SINGULARITY_CALCULATOR_SITE = $(call github,singularityos-lab,singularity-calculator,$(SINGULARITY_CALCULATOR_VERSION))
SINGULARITY_CALCULATOR_LICENSE = GPL-3.0+
SINGULARITY_CALCULATOR_LICENSE_FILES = LICENSE
SINGULARITY_CALCULATOR_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_CALCULATOR_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_CALCULATOR_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-calculator,singularity-calculator)
endef
SINGULARITY_CALCULATOR_PRE_CONFIGURE_HOOKS += SINGULARITY_CALCULATOR_BUILD_FOUNDATION

SINGULARITY_CALCULATOR_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-calculator

$(eval $(meson-package))
