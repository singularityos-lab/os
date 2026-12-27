################################################################################
#
# singularity-store
#
################################################################################

SINGULARITY_STORE_VERSION = 2b50cd483d1892d6aec8aacc5b8b57cf279ad865
SINGULARITY_STORE_SITE = $(call github,singularityos-lab,singularity-store,$(SINGULARITY_STORE_VERSION))
SINGULARITY_STORE_LICENSE = GPL-3.0+
SINGULARITY_STORE_LICENSE_FILES = LICENSE
SINGULARITY_STORE_INSTALL_STAGING = YES
SINGULARITY_STORE_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit nettle

SINGULARITY_STORE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_STORE_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-store,singularity-store)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-store-updates,singularity-store-updates)
endef
SINGULARITY_STORE_PRE_CONFIGURE_HOOKS += SINGULARITY_STORE_BUILD_FOUNDATION

SINGULARITY_STORE_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-store \
	-Dfoundation_updates_binary=$(@D)/build-foundation/singularity-store-updates

$(eval $(meson-package))
