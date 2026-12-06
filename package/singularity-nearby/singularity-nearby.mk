################################################################################
#
# singularity-nearby
#
################################################################################

SINGULARITY_NEARBY_VERSION = 7cc9086d5927f1edc9fe6e96cba44eebd32153d8
SINGULARITY_NEARBY_SITE = $(call github,singularityos-lab,singularity-nearby,$(SINGULARITY_NEARBY_VERSION))
SINGULARITY_NEARBY_LICENSE = GPL-3.0+
SINGULARITY_NEARBY_LICENSE_FILES = LICENSE
SINGULARITY_NEARBY_DEPENDENCIES = host-pkgconf host-vala libglib2 json-glib libgee gnutls

SINGULARITY_NEARBY_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

$(eval $(meson-package))
