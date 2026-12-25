################################################################################
#
# singularity-disks
#
################################################################################

SINGULARITY_DISKS_VERSION = 2a488c84638889425d8b2592f0c8e3e53bce0629
SINGULARITY_DISKS_SITE = $(call github,singularityos-lab,singularity-disks,$(SINGULARITY_DISKS_VERSION))
SINGULARITY_DISKS_LICENSE = GPL-3.0+
SINGULARITY_DISKS_LICENSE_FILES = LICENSE
SINGULARITY_DISKS_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_DISKS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_DISKS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-disks,singularity-disks)
endef
SINGULARITY_DISKS_PRE_CONFIGURE_HOOKS += SINGULARITY_DISKS_BUILD_FOUNDATION

SINGULARITY_DISKS_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-disks

$(eval $(meson-package))
