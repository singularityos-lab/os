################################################################################
#
# singularity-maps
#
################################################################################

SINGULARITY_MAPS_VERSION = c1e8652c79912e30c560d1139a5a26378187526b
SINGULARITY_MAPS_SITE = $(call github,singularityos-lab,singularity-maps,$(SINGULARITY_MAPS_VERSION))
SINGULARITY_MAPS_LICENSE = GPL-3.0+
SINGULARITY_MAPS_LICENSE_FILES = LICENSE
SINGULARITY_MAPS_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib libsoup3

SINGULARITY_MAPS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_MAPS_DEPENDENCIES += host-iride
SINGULARITY_MAPS_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
