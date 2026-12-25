################################################################################
#
# sinty-screen-reader
#
################################################################################

SINTY_SCREEN_READER_VERSION = 7cf3c90ff5995eed7a501983741ceabf043283f8
SINTY_SCREEN_READER_SITE = $(call github,singularityos-lab,sinty-screen-reader,$(SINTY_SCREEN_READER_VERSION))
SINTY_SCREEN_READER_LICENSE = GPL-3.0-only
SINTY_SCREEN_READER_LICENSE_FILES = LICENSE
SINTY_SCREEN_READER_DEPENDENCIES = host-pkgconf host-gettext singularity-toolkit

define SINTY_SCREEN_READER_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,sinty-screen-reader,sinty-screen-reader)
endef
SINTY_SCREEN_READER_PRE_CONFIGURE_HOOKS += SINTY_SCREEN_READER_BUILD_FOUNDATION

SINTY_SCREEN_READER_CONF_OPTS = \
	-Dfoundation_binary=$(@D)/build-foundation/sinty-screen-reader

$(eval $(meson-package))
