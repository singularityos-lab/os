################################################################################
#
# singularity-machines
#
################################################################################

SINGULARITY_MACHINES_VERSION = b6d84fe6cd85680fe6caced2a8de09a31569c83f
SINGULARITY_MACHINES_SITE = $(call github,singularityos-lab,singularity-machines,$(SINGULARITY_MACHINES_VERSION))
SINGULARITY_MACHINES_LICENSE = GPL-3.0+
SINGULARITY_MACHINES_LICENSE_FILES = LICENSE
SINGULARITY_MACHINES_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib

SINGULARITY_MACHINES_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_MACHINES_DEPENDENCIES += host-iride
SINGULARITY_MACHINES_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
