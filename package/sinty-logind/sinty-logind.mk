################################################################################
#
# sinty-logind
#
################################################################################

SINTY_LOGIND_VERSION = ad61b5c91b1779f275a4aa0f71d5976a4e42b0bd
SINTY_LOGIND_SITE = $(call github,singularityos-lab,sinty-logind,$(SINTY_LOGIND_VERSION))
SINTY_LOGIND_LICENSE = GPL-3.0-only
SINTY_LOGIND_LICENSE_FILES = LICENSE
SINTY_LOGIND_DEPENDENCIES = host-foundation host-foundation-build linux-pam

define SINTY_LOGIND_BUILD_CMDS
	cd $(@D)/sinty-logind && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-logind
	cd $(@D)/sinty-login-ready && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-login-ready
endef

define SINTY_LOGIND_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-logind $(TARGET_DIR)/usr/libexec/sinty-logind
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-login-ready $(TARGET_DIR)/usr/libexec/sinty-login-ready
	mkdir -p $(TARGET_DIR)/etc/atom/health.d
	ln -sf /usr/libexec/sinty-login-ready $(TARGET_DIR)/etc/atom/health.d/50-login
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-logind.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-logind.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.login1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/org.freedesktop.login1.conf
endef

$(eval $(generic-package))
