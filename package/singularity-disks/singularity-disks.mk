################################################################################
#
# singularity-disks
#
################################################################################

SINGULARITY_DISKS_VERSION = 40be01a45cce0af974b59c6ebcf4440993add318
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
