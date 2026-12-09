################################################################################
#
# singularity-edit
#
################################################################################

SINGULARITY_EDIT_VERSION = 30b7820e9111f419b73e73dd87f8ac407438e2fe
SINGULARITY_EDIT_SITE = $(call github,singularityos-lab,singularity-edit,$(SINGULARITY_EDIT_VERSION))
SINGULARITY_EDIT_LICENSE = GPL-3.0+
SINGULARITY_EDIT_LICENSE_FILES = LICENSE
SINGULARITY_EDIT_INSTALL_STAGING = YES
SINGULARITY_EDIT_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee gtksourceview json-glib libsecret libsoup3 vte-gtk4 fotone

SINGULARITY_EDIT_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_EDIT_DEPENDENCIES += host-iride
SINGULARITY_EDIT_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
