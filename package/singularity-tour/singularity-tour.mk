################################################################################
#
# singularity-tour
#
################################################################################

SINGULARITY_TOUR_VERSION = f7a7e7385464c57ed79ed08346071ffdb288f35e
SINGULARITY_TOUR_SITE = $(call github,singularityos-lab,singularity-tour,$(SINGULARITY_TOUR_VERSION))
SINGULARITY_TOUR_LICENSE = GPL-3.0+
SINGULARITY_TOUR_LICENSE_FILES = LICENSE
SINGULARITY_TOUR_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee pango json-glib

SINGULARITY_TOUR_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_TOUR_DEPENDENCIES += host-iride
SINGULARITY_TOUR_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
