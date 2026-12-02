################################################################################
#
# sinty-cast
#
################################################################################

SINTY_CAST_VERSION = 035cdf6e4e18e32461ba14e2b281b9265e620337
SINTY_CAST_SITE = $(call github,singularityos-lab,sinty-media,$(SINTY_CAST_VERSION))
SINTY_CAST_LICENSE = GPL-3.0
SINTY_CAST_LICENSE_FILES = LICENSE
SINTY_CAST_DEPENDENCIES = host-foundation host-pkgconf host-wayland wayland pipewire libva

define SINTY_CAST_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D)/sinty-cast \
		FOUNDATION_SDK_ROOT="$(HOST_FOUNDATION_SDK)" PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)" \
		CC="$(TARGET_CC)" CFLAGS="$(TARGET_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)" \
		BUILD_DIR=$(@D)/out cast cast-audio
endef

define SINTY_CAST_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty-cast $(TARGET_DIR)/usr/bin/sinty-cast
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty-cast-audio $(TARGET_DIR)/usr/bin/sinty-cast-audio
endef

$(eval $(generic-package))
