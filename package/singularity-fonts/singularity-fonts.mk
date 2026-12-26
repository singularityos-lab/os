################################################################################
#
# singularity-fonts
#
################################################################################

SINGULARITY_FONTS_VERSION = 6140f1f171c834a1c9cd7772af462d0ecd2100b7
SINGULARITY_FONTS_SITE = $(call github,singularityos-lab,singularity-fonts,$(SINGULARITY_FONTS_VERSION))
SINGULARITY_FONTS_LICENSE = GPL-3.0+
SINGULARITY_FONTS_LICENSE_FILES = LICENSE
SINGULARITY_FONTS_INSTALL_STAGING = YES
SINGULARITY_FONTS_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit pango

SINGULARITY_FONTS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_FONTS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-fonts,singularity-fonts)
	$(call SINGULARITY_TOOLKIT_PROGRAM,plugin,libfont-previews.so)
endef
SINGULARITY_FONTS_PRE_CONFIGURE_HOOKS += SINGULARITY_FONTS_BUILD_FOUNDATION

SINGULARITY_FONTS_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-fonts \
	-Dfoundation_font_previews=$(@D)/build-foundation/libfont-previews.so

$(eval $(meson-package))
