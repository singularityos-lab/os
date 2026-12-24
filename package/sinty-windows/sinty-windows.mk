################################################################################
#
# sinty-windows
#
################################################################################

SINTY_WINDOWS_VERSION = 57068312fdcf92d9b1e3574c43456843e355de13
SINTY_WINDOWS_SITE = $(call github,singularityos-lab,sinty-android,$(SINTY_WINDOWS_VERSION))
SINTY_WINDOWS_LICENSE = GPL-3.0-only
SINTY_WINDOWS_LICENSE_FILES = LICENSE
SINTY_WINDOWS_DEPENDENCIES = host-foundation host-foundation-build singularity-toolkit

define SINTY_WINDOWS_BUILD_CMDS
	$(call SINGULARITY_TOOLKIT_PROGRAM,sinty-windows,sinty-windows)
	cd $(@D)/sinty-apk && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build-foundation/sinty-apk
endef

define SINTY_WINDOWS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build-foundation/sinty-windows $(TARGET_DIR)/usr/bin/sinty-windows
	$(INSTALL) -D -m 0755 $(@D)/build-foundation/sinty-apk $(TARGET_DIR)/usr/bin/sinty-apk
	$(INSTALL) -D -m 0644 $(@D)/sinty-windows/data/dev.sinty.virtualization.windows.desktop \
		$(TARGET_DIR)/usr/share/applications/dev.sinty.virtualization.windows.desktop
endef

$(eval $(generic-package))
