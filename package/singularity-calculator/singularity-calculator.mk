################################################################################
#
# singularity-calculator
#
################################################################################

SINGULARITY_CALCULATOR_VERSION = 52fb8e5c21144d7c33e26db792321c142a499567
SINGULARITY_CALCULATOR_SITE = $(call github,singularityos-lab,singularity-calculator,$(SINGULARITY_CALCULATOR_VERSION))
SINGULARITY_CALCULATOR_LICENSE = GPL-3.0+
SINGULARITY_CALCULATOR_LICENSE_FILES = LICENSE
SINGULARITY_CALCULATOR_DEPENDENCIES = host-foundation host-foundation-build \
	host-pkgconf host-gettext host-iride libsingularity sit

SINGULARITY_CALCULATOR_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_CALCULATOR_BUILD_FOUNDATION
	mkdir -p $(@D)/build-foundation
	cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config --cflags gobject-2.0 )" && \
	cd $(@D)/singularity-calculator && $(FOUNDATION_TARGET_ENV) \
		CFLAGS="$(TARGET_CFLAGS) $$cflags" \
		$(FOUNDATION_TARGET_BUILD) --link sinty-system-core \
		-o $(@D)/build-foundation/singularity-calculator
endef
SINGULARITY_CALCULATOR_PRE_CONFIGURE_HOOKS += SINGULARITY_CALCULATOR_BUILD_FOUNDATION

SINGULARITY_CALCULATOR_CONF_OPTS += -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-calculator

$(eval $(meson-package))
