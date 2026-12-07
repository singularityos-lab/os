################################################################################
#
# singularity-widgets
#
################################################################################

SINGULARITY_WIDGETS_VERSION = dc4fab6584bbae9e0b489ce2fd4646f5eb885ff7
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
