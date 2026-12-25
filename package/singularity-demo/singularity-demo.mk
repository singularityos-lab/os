################################################################################
#
# singularity-demo
#
################################################################################

SINGULARITY_DEMO_VERSION = 866ee06f43060fd1752205f67c0a8e9e13e092c4
SINGULARITY_DEMO_SITE = $(call github,singularityos-lab,singularity-demo,$(SINGULARITY_DEMO_VERSION))
SINGULARITY_DEMO_LICENSE = GPL-3.0+
SINGULARITY_DEMO_LICENSE_FILES = LICENSE
SINGULARITY_DEMO_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libsecret

SINGULARITY_DEMO_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

$(eval $(meson-package))
