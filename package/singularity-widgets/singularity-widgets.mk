################################################################################
#
# singularity-widgets
#
################################################################################

SINGULARITY_WIDGETS_VERSION = 919961b5ea0236cf231e6790589b56de6f36abfd
SINGULARITY_WIDGETS_SITE = $(call github,singularityos-lab,singularity-widgets,$(SINGULARITY_WIDGETS_VERSION))
SINGULARITY_WIDGETS_LICENSE = GPL-3.0+
SINGULARITY_WIDGETS_LICENSE_FILES = LICENSE
SINGULARITY_WIDGETS_INSTALL_STAGING = YES
SINGULARITY_WIDGETS_DEPENDENCIES = \
	host-pkgconf \
	host-vala \
	libsingularity \
	sit \
	libgee

$(eval $(meson-package))
