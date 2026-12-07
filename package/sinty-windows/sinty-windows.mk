################################################################################
#
# sinty-windows
#
################################################################################

SINTY_WINDOWS_VERSION = 6e1a551026c9e8c701ab3931da27acd3ca1dfdb3
SINTY_WINDOWS_SITE = $(call github,singularityos-lab,sinty-android,$(SINTY_WINDOWS_VERSION))
SINTY_WINDOWS_SUBDIR = sinty-windows
SINTY_WINDOWS_LICENSE = GPL-3.0-only
SINTY_WINDOWS_LICENSE_FILES = LICENSE
SINTY_WINDOWS_DEPENDENCIES = host-foundation host-foundation-build host-pkgconf host-vala libsingularity libgtk4 libgee gdk-pixbuf

define SINTY_WINDOWS_BUILD_APK
	cd $(@D)/sinty-apk && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build-apk/sinty-apk
endef
SINTY_WINDOWS_POST_BUILD_HOOKS += SINTY_WINDOWS_BUILD_APK

define SINTY_WINDOWS_INSTALL_APK
	$(INSTALL) -D -m 0755 $(@D)/build-apk/sinty-apk $(TARGET_DIR)/usr/bin/sinty-apk
endef
SINTY_WINDOWS_POST_INSTALL_TARGET_HOOKS += SINTY_WINDOWS_INSTALL_APK

$(eval $(meson-package))
