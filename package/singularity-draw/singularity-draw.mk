################################################################################
#
# singularity-draw
#
################################################################################

SINGULARITY_DRAW_VERSION = 621edc1dda1cab63fcb4d92fd2cdc583a95fd0eb
SINGULARITY_DRAW_SITE = $(call github,singularityos-lab,singularity-draw,$(SINGULARITY_DRAW_VERSION))
SINGULARITY_DRAW_LICENSE = GPL-3.0+
SINGULARITY_DRAW_LICENSE_FILES = LICENSE
SINGULARITY_DRAW_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit cairo gdk-pixbuf libgee json-glib libxml2 pango sqlite zlib

SINGULARITY_DRAW_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_DRAW_DEPENDENCIES += host-iride
SINGULARITY_DRAW_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
