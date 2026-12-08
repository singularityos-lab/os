################################################################################
#
# singularity-atelier
#
################################################################################

SINGULARITY_ATELIER_VERSION = 5e1c0833823218d3e89a041cb26c4b1057bcdb23
SINGULARITY_ATELIER_SITE = $(call github,singularityos-lab,singularity-atelier,$(SINGULARITY_ATELIER_VERSION))
SINGULARITY_ATELIER_LICENSE = GPL-3.0+
SINGULARITY_ATELIER_LICENSE_FILES = LICENSE
SINGULARITY_ATELIER_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit cairo gdk-pixbuf libgee gstreamer1 json-glib lcms2 libpeas2 libxml2 pango zlib

SINGULARITY_ATELIER_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_ATELIER_DEPENDENCIES += host-iride
SINGULARITY_ATELIER_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
