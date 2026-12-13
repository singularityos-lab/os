################################################################################
#
# singularity-leafs
#
################################################################################

SINGULARITY_LEAFS_VERSION = b6db19060cbb52297b6458f0d851b9c90b517480
SINGULARITY_LEAFS_SITE = $(call github,singularityos-lab,singularity-leafs,$(SINGULARITY_LEAFS_VERSION))
SINGULARITY_LEAFS_LICENSE = GPL-3.0+
SINGULARITY_LEAFS_LICENSE_FILES = LICENSE
SINGULARITY_LEAFS_DEPENDENCIES = host-foundation host-foundation-build host-pkgconf \
	host-gettext host-iride libsingularity sit libsecret

SINGULARITY_LEAFS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_LEAFS_BUILD_FOUNDATION
	mkdir -p $(@D)/build-foundation
	cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config --cflags gobject-2.0 )" && \
	cd $(@D)/leafs && $(FOUNDATION_TARGET_ENV) FOUNDATION_REPORT_MEMORY=1 \
		CFLAGS="$(TARGET_CFLAGS) $$cflags" \
		$(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build-foundation/singularity-leafs
endef
SINGULARITY_LEAFS_PRE_CONFIGURE_HOOKS += SINGULARITY_LEAFS_BUILD_FOUNDATION

SINGULARITY_LEAFS_CONF_OPTS += -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-leafs

$(eval $(meson-package))
