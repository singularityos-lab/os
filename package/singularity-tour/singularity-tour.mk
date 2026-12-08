################################################################################
#
# singularity-tour
#
################################################################################

SINGULARITY_TOUR_VERSION = 0bede3678438099a9d4e53126a19df9a34ca8661
SINGULARITY_TOUR_SITE = $(call github,singularityos-lab,singularity-tour,$(SINGULARITY_TOUR_VERSION))
SINGULARITY_TOUR_LICENSE = GPL-3.0+
SINGULARITY_TOUR_LICENSE_FILES = LICENSE
SINGULARITY_TOUR_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee pango json-glib

SINGULARITY_TOUR_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_TOUR_DEPENDENCIES += host-iride
SINGULARITY_TOUR_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
