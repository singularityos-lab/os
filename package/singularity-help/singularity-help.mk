################################################################################
#
# singularity-help
#
################################################################################

SINGULARITY_HELP_VERSION = 7ee592170053047847dc0d35fcf44af5df18c7ec
SINGULARITY_HELP_SITE = $(call github,singularityos-lab,singularity-help,$(SINGULARITY_HELP_VERSION))
SINGULARITY_HELP_LICENSE = GPL-3.0+
SINGULARITY_HELP_LICENSE_FILES = LICENSE
SINGULARITY_HELP_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libxml2 pango

SINGULARITY_HELP_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_HELP_DEPENDENCIES += host-iride
SINGULARITY_HELP_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
