################################################################################
#
# singularity-files
#
################################################################################

SINGULARITY_FILES_VERSION = fc07fd96554129ffdcd73bbab59ec10586a394e0
SINGULARITY_FILES_SITE = $(call github,singularityos-lab,singularity-files,$(SINGULARITY_FILES_VERSION))
SINGULARITY_FILES_LICENSE = GPL-3.0+
SINGULARITY_FILES_LICENSE_FILES = LICENSE
SINGULARITY_FILES_INSTALL_STAGING = YES
SINGULARITY_FILES_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libpeas2 json-glib libarchive

SINGULARITY_FILES_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_FILES_DEPENDENCIES += host-iride
SINGULARITY_FILES_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
