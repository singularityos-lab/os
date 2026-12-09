################################################################################
#
# singularity-write
#
################################################################################

SINGULARITY_WRITE_VERSION = 9ddbe68db02444a3755f56a3ec2ef3861a270513
SINGULARITY_WRITE_SITE = $(call github,singularityos-lab,singularity-write,$(SINGULARITY_WRITE_VERSION))
SINGULARITY_WRITE_LICENSE = GPL-3.0+
SINGULARITY_WRITE_LICENSE_FILES = LICENSE
SINGULARITY_WRITE_INSTALL_STAGING = YES
SINGULARITY_WRITE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee fotone gtksourceview poppler

SINGULARITY_WRITE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_WRITE_DEPENDENCIES += host-iride
SINGULARITY_WRITE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
