################################################################################
#
# sinty-logind
#
################################################################################

SINTY_LOGIND_VERSION = 365a614433b911fa36ad1bd1db6f359c0c1e100b
SINTY_LOGIND_SITE = $(call github,singularityos-lab,sinty-logind,$(SINTY_LOGIND_VERSION))
SINTY_LOGIND_LICENSE = GPL-3.0-only
SINTY_LOGIND_LICENSE_FILES = LICENSE
SINTY_LOGIND_DEPENDENCIES = host-foundation host-foundation-build linux-pam

define SINTY_LOGIND_BUILD_CMDS
	cd $(@D)/sinty-logind && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-logind
endef

define SINTY_LOGIND_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-logind $(TARGET_DIR)/usr/libexec/sinty-logind
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-logind.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-logind.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.login1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/org.freedesktop.login1.conf
endef

$(eval $(generic-package))
