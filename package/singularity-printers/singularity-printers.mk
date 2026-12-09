################################################################################
#
# singularity-printers
#
################################################################################

SINGULARITY_PRINTERS_VERSION = 41913e0c3efef1c2ea12a67e4966937ac8834d85
SINGULARITY_PRINTERS_SITE = $(call github,singularityos-lab,singularity-printers,$(SINGULARITY_PRINTERS_VERSION))
SINGULARITY_PRINTERS_LICENSE = GPL-3.0+
SINGULARITY_PRINTERS_LICENSE_FILES = LICENSE
SINGULARITY_PRINTERS_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee

SINGULARITY_PRINTERS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

$(eval $(meson-package))
