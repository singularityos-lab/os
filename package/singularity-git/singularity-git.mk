################################################################################
#
# singularity-git
#
################################################################################

SINGULARITY_GIT_VERSION = efbcd83db3dcfe3b9c6c09e136e2ced0794add8a
SINGULARITY_GIT_SITE = $(call github,singularityos-lab,singularity-git,$(SINGULARITY_GIT_VERSION))
SINGULARITY_GIT_LICENSE = GPL-3.0+
SINGULARITY_GIT_LICENSE_FILES = LICENSE
SINGULARITY_GIT_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee gtksourceview

SINGULARITY_GIT_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_GIT_DEPENDENCIES += host-iride
SINGULARITY_GIT_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
