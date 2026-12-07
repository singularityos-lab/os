################################################################################
#
# singularity-fonts
#
################################################################################

SINGULARITY_FONTS_VERSION = 10a552f7b806e10b49749f2848692c32a4edeeac
SINGULARITY_FONTS_SITE = $(call github,singularityos-lab,singularity-fonts,$(SINGULARITY_FONTS_VERSION))
SINGULARITY_FONTS_LICENSE = GPL-3.0+
SINGULARITY_FONTS_LICENSE_FILES = LICENSE
SINGULARITY_FONTS_INSTALL_STAGING = YES
SINGULARITY_FONTS_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee libpeas2 pango

SINGULARITY_FONTS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_FONTS_DEPENDENCIES += host-iride
SINGULARITY_FONTS_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
