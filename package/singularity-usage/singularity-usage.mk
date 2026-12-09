################################################################################
#
# singularity-usage
#
################################################################################

SINGULARITY_USAGE_VERSION = daab6692eb4c4575b81a874ce68e363758729fe7
SINGULARITY_USAGE_SITE = $(call github,singularityos-lab,singularity-usage,$(SINGULARITY_USAGE_VERSION))
SINGULARITY_USAGE_LICENSE = GPL-3.0+
SINGULARITY_USAGE_LICENSE_FILES = LICENSE
SINGULARITY_USAGE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee

SINGULARITY_USAGE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_USAGE_DEPENDENCIES += host-iride
SINGULARITY_USAGE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
