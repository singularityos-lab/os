################################################################################
#
# sinty-keyd
#
################################################################################

SINTY_KEYD_VERSION = 18b9718a0f82da350a6999c0a82b67da996155e4
SINTY_KEYD_SITE = $(call github,singularityos-lab,sinty-keyd,$(SINTY_KEYD_VERSION))
SINTY_KEYD_LICENSE = GPL-3.0-only
SINTY_KEYD_LICENSE_FILES = LICENSE
SINTY_KEYD_DEPENDENCIES = host-foundation host-foundation-build openssl sinty-crypto

define SINTY_KEYD_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/sinty-keyd
endef

define SINTY_KEYD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-keyd $(TARGET_DIR)/usr/libexec/sinty-keyd
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-keyd.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-keyd.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-keyd.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/sinty-keyd.conf
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.Key1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/dev.sinty.Key1.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.key.policy $(TARGET_DIR)/usr/share/polkit-1/actions/dev.sinty.key.policy
endef

$(eval $(generic-package))
