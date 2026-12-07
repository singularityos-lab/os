################################################################################
#
# singularity-store
#
################################################################################

SINGULARITY_STORE_VERSION = 3ebf8578dbbfb621445737880175d952962aaec2
SINGULARITY_STORE_SITE = $(call github,singularityos-lab,singularity-store,$(SINGULARITY_STORE_VERSION))
SINGULARITY_STORE_LICENSE = GPL-3.0+
SINGULARITY_STORE_LICENSE_FILES = LICENSE
SINGULARITY_STORE_INSTALL_STAGING = YES
SINGULARITY_STORE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libsoup3 json-glib nettle

SINGULARITY_STORE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_STORE_DEPENDENCIES += host-iride
SINGULARITY_STORE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
