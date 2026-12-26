################################################################################
#
# singularity-backups
#
################################################################################

SINGULARITY_BACKUPS_VERSION = 2db3d1b1f629e8913d7f4e40ecb2897a91b7c7a1
SINGULARITY_BACKUPS_SITE = $(call github,singularityos-lab,singularity-backups,$(SINGULARITY_BACKUPS_VERSION))
SINGULARITY_BACKUPS_LICENSE = GPL-3.0+
SINGULARITY_BACKUPS_LICENSE_FILES = LICENSE
SINGULARITY_BACKUPS_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit libsecret

SINGULARITY_BACKUPS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_BACKUPS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-backups,singularity-backups)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-backups-daemon,singularity-backups-daemon)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-backups-system-helper,singularity-backups-system-helper)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-backups-cpak,singularity-backups-cpak)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-backups-cloud,singularity-backups-cloud)
endef
SINGULARITY_BACKUPS_PRE_CONFIGURE_HOOKS += SINGULARITY_BACKUPS_BUILD_FOUNDATION

SINGULARITY_BACKUPS_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binaries=$(@D)/build-foundation

$(eval $(meson-package))
