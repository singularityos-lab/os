################################################################################
#
# singularity-logs
#
################################################################################

SINGULARITY_LOGS_VERSION = 94ca462b98135237ad656b763d83ab647d4021ee
SINGULARITY_LOGS_SITE = $(call github,singularityos-lab,singularity-logs,$(SINGULARITY_LOGS_VERSION))
SINGULARITY_LOGS_LICENSE = GPL-3.0+
SINGULARITY_LOGS_LICENSE_FILES = LICENSE
SINGULARITY_LOGS_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib

SINGULARITY_LOGS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_LOGS_DEPENDENCIES += host-iride
SINGULARITY_LOGS_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
