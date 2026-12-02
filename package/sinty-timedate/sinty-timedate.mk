################################################################################
#
# sinty-timedate
#
################################################################################

SINTY_TIMEDATE_VERSION = 974e693260555a760d8b4997af0d05ef9115e4ee
SINTY_TIMEDATE_SITE = $(call github,singularityos-lab,sinty-timedate,$(SINTY_TIMEDATE_VERSION))
SINTY_TIMEDATE_LICENSE = MIT
SINTY_TIMEDATE_LICENSE_FILES = LICENSE
SINTY_TIMEDATE_DEPENDENCIES = host-foundation host-foundation-build libsingularity

define SINTY_TIMEDATE_BUILD_CMDS
	cd $(@D)/sinty-timedated && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link sinty-system-core -o $(@D)/build/sinty-timedated
	cd $(@D)/sinty-timedate && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link sinty-system-core -o $(@D)/build/sinty-timedate
endef

define SINTY_TIMEDATE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-timedate $(TARGET_DIR)/usr/bin/sinty-timedate
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-timedated $(TARGET_DIR)/usr/libexec/sinty-timedated
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-timedated.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-timedated.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.timedate1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/org.freedesktop.timedate1.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/org.freedesktop.timedate1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/org.freedesktop.timedate1.conf
endef

$(eval $(generic-package))
