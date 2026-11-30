################################################################################
#
# sinty-powerd
#
################################################################################

SINTY_POWERD_VERSION = e38f6bdcecd03e785bb3be8dce89674755ba605c
SINTY_POWERD_SITE = $(call github,singularityos-lab,sinty-powerd,$(SINTY_POWERD_VERSION))
SINTY_POWERD_LICENSE = GPL-3.0-only
SINTY_POWERD_LICENSE_FILES = LICENSE
SINTY_POWERD_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_POWERD_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/sinty-powerd
endef

define SINTY_POWERD_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-powerd $(TARGET_DIR)/usr/libexec/sinty-powerd
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-powerd.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-powerd.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-powerd.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/sinty-powerd.conf
	for n in org.freedesktop.UPower org.freedesktop.UPower.PowerProfiles net.hadess.PowerProfiles; do \
		$(INSTALL) -D -m 0644 $(@D)/packaging/$$n.service $(TARGET_DIR)/usr/share/dbus-1/system-services/$$n.service || exit 1; \
	done
endef

$(eval $(generic-package))
