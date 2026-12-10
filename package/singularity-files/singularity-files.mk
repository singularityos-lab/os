################################################################################
#
# singularity-files
#
################################################################################

SINGULARITY_FILES_VERSION = 34bd14ea35cbf6fc6dbbc3da72175a08c20c28fd
SINGULARITY_FILES_SITE = $(call github,singularityos-lab,singularity-files,$(SINGULARITY_FILES_VERSION))
SINGULARITY_FILES_LICENSE = GPL-3.0+
SINGULARITY_FILES_LICENSE_FILES = LICENSE
SINGULARITY_FILES_INSTALL_STAGING = YES
SINGULARITY_FILES_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libpeas2 json-glib libarchive

SINGULARITY_FILES_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_FILES_DEPENDENCIES += host-iride
SINGULARITY_FILES_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
