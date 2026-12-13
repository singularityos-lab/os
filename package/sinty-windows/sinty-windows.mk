################################################################################
#
# sinty-windows
#
################################################################################

SINTY_WINDOWS_VERSION = afaba32010953e4ae75fcd8d39dcea069e8a14ea
SINTY_WINDOWS_SITE = $(call github,singularityos-lab,sinty-android,$(SINTY_WINDOWS_VERSION))
SINTY_WINDOWS_LICENSE = GPL-3.0-only
SINTY_WINDOWS_LICENSE_FILES = LICENSE
SINTY_WINDOWS_DEPENDENCIES = host-foundation host-foundation-build host-pkgconf libsingularity sit gdk-pixbuf

define SINTY_WINDOWS_BUILD_CMDS
	cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config --cflags gobject-2.0 )" && \
	for program in sinty-windows sinty-apk; do \
		(cd $(@D)/$$program && $(FOUNDATION_TARGET_ENV) \
			CFLAGS="$(TARGET_CFLAGS) $$cflags" \
			$(FOUNDATION_TARGET_BUILD) -o $(@D)/build-out/$$program) || exit 1; \
	done
endef

define SINTY_WINDOWS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build-out/sinty-windows $(TARGET_DIR)/usr/bin/sinty-windows
	$(INSTALL) -D -m 0755 $(@D)/build-out/sinty-apk $(TARGET_DIR)/usr/bin/sinty-apk
	$(INSTALL) -D -m 0644 $(@D)/sinty-windows/data/dev.sinty.virtualization.windows.desktop \
		$(TARGET_DIR)/usr/share/applications/dev.sinty.virtualization.windows.desktop
endef

$(eval $(generic-package))
