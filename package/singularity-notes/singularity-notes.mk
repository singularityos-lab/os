################################################################################
#
# singularity-notes
#
################################################################################

SINGULARITY_NOTES_VERSION = 5bdf62f792a5936445a4aa1245b8fb597b36772f
SINGULARITY_NOTES_SITE = $(call github,singularityos-lab,singularity-notes,$(SINGULARITY_NOTES_VERSION))
SINGULARITY_NOTES_LICENSE = GPL-3.0+
SINGULARITY_NOTES_LICENSE_FILES = LICENSE
SINGULARITY_NOTES_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee gnutls gstreamer1 json-glib libsoup3 libxml2 pango poppler zlib

SINGULARITY_NOTES_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_NOTES_DEPENDENCIES += host-iride
SINGULARITY_NOTES_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
