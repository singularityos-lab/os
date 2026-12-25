################################################################################
#
# sinty-portal-validators
#
################################################################################

SINTY_PORTAL_VALIDATORS_VERSION = 9ce03b38914be3cfac0d33e7f55fe7d4b407cc45
SINTY_PORTAL_VALIDATORS_SITE = $(call github,singularityos-lab,sinty-portal-validators,$(SINTY_PORTAL_VALIDATORS_VERSION))
SINTY_PORTAL_VALIDATORS_LICENSE = GPL-3.0-only
SINTY_PORTAL_VALIDATORS_LICENSE_FILES = LICENSE
SINTY_PORTAL_VALIDATORS_DEPENDENCIES = host-foundation host-foundation-build \
	xdg-desktop-portal gdk-pixbuf gstreamer1 gst1-plugins-base

define SINTY_PORTAL_VALIDATORS_BUILD_CMDS
	cd $(@D)/xdg-desktop-portal-validate-icon && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/xdg-desktop-portal-validate-icon
	cd $(@D)/xdg-desktop-portal-validate-sound && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/xdg-desktop-portal-validate-sound
endef

define SINTY_PORTAL_VALIDATORS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/xdg-desktop-portal-validate-icon \
		$(TARGET_DIR)/usr/libexec/xdg-desktop-portal-validate-icon
	$(INSTALL) -D -m 0755 $(@D)/build/xdg-desktop-portal-validate-sound \
		$(TARGET_DIR)/usr/libexec/xdg-desktop-portal-validate-sound
endef

$(eval $(generic-package))
