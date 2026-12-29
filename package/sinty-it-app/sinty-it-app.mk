################################################################################
#
# sinty-it-app
#
################################################################################

SINTY_IT_APP_VERSION = 3922bccafac684d9818d09198526e3fc5a987c8e
SINTY_IT_APP_SITE = $(call github,singularityos-lab,sinty-it,$(SINTY_IT_APP_VERSION))
SINTY_IT_APP_DL_SUBDIR = sinty-it
SINTY_IT_APP_SUBDIR = app
SINTY_IT_APP_LICENSE = GPL-3.0-only
SINTY_IT_APP_LICENSE_FILES = LICENSE
SINTY_IT_APP_DEPENDENCIES = host-pkgconf host-gettext singularity-toolkit

SINTY_IT_APP_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINTY_IT_APP_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,app/sinty-it-app,sinty-it-app)
endef
SINTY_IT_APP_PRE_CONFIGURE_HOOKS += SINTY_IT_APP_BUILD_FOUNDATION

SINTY_IT_APP_CONF_OPTS = \
	-Dfoundation_binary=$(@D)/build-foundation/sinty-it-app

$(eval $(meson-package))
