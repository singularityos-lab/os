################################################################################
#
# singularity-store
#
################################################################################

SINGULARITY_STORE_VERSION = 1dd6ac4d2d2e400d3f43c24029f3e218246faf35
SINGULARITY_STORE_SITE = $(call github,singularityos-lab,singularity-store,$(SINGULARITY_STORE_VERSION))
SINGULARITY_STORE_LICENSE = GPL-3.0+
SINGULARITY_STORE_LICENSE_FILES = LICENSE
SINGULARITY_STORE_INSTALL_STAGING = YES
SINGULARITY_STORE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libsoup3 json-glib nettle

SINGULARITY_STORE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_STORE_DEPENDENCIES += host-iride
SINGULARITY_STORE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
