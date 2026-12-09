################################################################################
#
# singularity-disks
#
################################################################################

SINGULARITY_DISKS_VERSION = 40e2e2cf5ec472a03c2f7c48d7777e65dc88d56c
SINGULARITY_DISKS_SITE = $(call github,singularityos-lab,singularity-disks,$(SINGULARITY_DISKS_VERSION))
SINGULARITY_DISKS_LICENSE = GPL-3.0+
SINGULARITY_DISKS_LICENSE_FILES = LICENSE
SINGULARITY_DISKS_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libpeas2

SINGULARITY_DISKS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_DISKS_DEPENDENCIES += host-iride
SINGULARITY_DISKS_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
