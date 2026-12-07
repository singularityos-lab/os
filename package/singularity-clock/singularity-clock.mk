################################################################################
#
# singularity-clock
#
################################################################################

SINGULARITY_CLOCK_VERSION = f91c89bd5b6bf15f2449537e1b1a7981fd502515
SINGULARITY_CLOCK_SITE = $(call github,singularityos-lab,singularity-clock,$(SINGULARITY_CLOCK_VERSION))
SINGULARITY_CLOCK_LICENSE = GPL-3.0+
SINGULARITY_CLOCK_LICENSE_FILES = LICENSE
SINGULARITY_CLOCK_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libpeas2

SINGULARITY_CLOCK_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_CLOCK_DEPENDENCIES += host-iride
SINGULARITY_CLOCK_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
