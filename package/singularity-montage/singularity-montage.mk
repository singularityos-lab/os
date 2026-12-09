################################################################################
#
# singularity-montage
#
################################################################################

SINGULARITY_MONTAGE_VERSION = 983d007158da5a3b0f8d4df4b642a76c49c6c741
SINGULARITY_MONTAGE_SITE = $(call github,singularityos-lab,singularity-montage,$(SINGULARITY_MONTAGE_VERSION))
SINGULARITY_MONTAGE_LICENSE = GPL-3.0+
SINGULARITY_MONTAGE_LICENSE_FILES = LICENSE
SINGULARITY_MONTAGE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit cairo gdk-pixbuf libgee gstreamer1 gst1-plugins-base json-glib libxml2 pango zlib

SINGULARITY_MONTAGE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_MONTAGE_DEPENDENCIES += host-iride
SINGULARITY_MONTAGE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
