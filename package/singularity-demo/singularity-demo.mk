################################################################################
#
# singularity-demo
#
################################################################################

SINGULARITY_DEMO_VERSION = a423887d6c979d5fe434ab86d834ad017547507b
SINGULARITY_DEMO_SITE = $(call github,singularityos-lab,singularity-demo,$(SINGULARITY_DEMO_VERSION))
SINGULARITY_DEMO_LICENSE = GPL-3.0+
SINGULARITY_DEMO_LICENSE_FILES = LICENSE
SINGULARITY_DEMO_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libsecret

SINGULARITY_DEMO_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

$(eval $(meson-package))
