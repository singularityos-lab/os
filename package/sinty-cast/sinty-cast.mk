################################################################################
#
# sinty-cast
#
################################################################################

SINTY_CAST_VERSION = b9b4db681b22989818340a00b46dab0bf5144be2
SINTY_CAST_SITE = $(call github,singularityos-lab,sinty-media,$(SINTY_CAST_VERSION))
SINTY_CAST_LICENSE = GPL-3.0
SINTY_CAST_LICENSE_FILES = LICENSE
SINTY_CAST_DEPENDENCIES = host-pkgconf host-wayland wayland pipewire gstreamer1 libva

SINTY_CAST_GLIBC = $(firstword $(subst -, ,$(GLIBC_VERSION)))

define SINTY_CAST_BUILD_CMDS
	cd $(@D) && $(TARGET_MAKE_ENV) PKG_CONFIG=$(PKG_CONFIG_HOST_BINARY) zig build cast cast-audio -Doptimize=ReleaseSafe \
		-Dtarget=$(call qstrip,$(BR2_ARCH))-linux-gnu$(if $(SINTY_CAST_GLIBC),.$(SINTY_CAST_GLIBC)) \
		-Dcpu=baseline \
		--search-prefix $(STAGING_DIR)/usr \
		--prefix $(@D)/out
endef

define SINTY_CAST_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty-cast $(TARGET_DIR)/usr/bin/sinty-cast
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty-cast-audio $(TARGET_DIR)/usr/bin/sinty-cast-audio
endef

$(eval $(generic-package))
