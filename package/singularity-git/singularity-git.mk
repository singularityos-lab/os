################################################################################
#
# singularity-git
#
################################################################################

SINGULARITY_GIT_VERSION = b7bbc2c798de7a328971b9a2021279423d0de86a
SINGULARITY_GIT_SITE = $(call github,singularityos-lab,singularity-git,$(SINGULARITY_GIT_VERSION))
SINGULARITY_GIT_LICENSE = GPL-3.0+
SINGULARITY_GIT_LICENSE_FILES = LICENSE
SINGULARITY_GIT_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee gtksourceview

SINGULARITY_GIT_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_GIT_DEPENDENCIES += host-iride
SINGULARITY_GIT_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
