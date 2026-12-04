################################################################################
#
# sinty-scheduler
#
################################################################################

SINTY_SCHEDULER_VERSION = c200d4607c54d4c1d611d0ff5f2e5fcbf9b1ef91
SINTY_SCHEDULER_SITE = $(call github,singularityos-lab,sinty-scheduler,$(SINTY_SCHEDULER_VERSION))
SINTY_SCHEDULER_LICENSE = GPL-2.0
SINTY_SCHEDULER_LICENSE_FILES = LICENSE
SINTY_SCHEDULER_MODULE_SUBDIRS = kmod
SINTY_SCHEDULER_DEPENDENCIES = host-foundation host-foundation-build libglib2 host-pkgconf
SINTY_SCHEDULER_CFLAGS = $(TARGET_CFLAGS) $(if $(BR2_x86_64),-march=x86-64-v2)

define SINTY_SCHEDULER_BUILD_CMDS
	$(TARGET_MAKE_ENV) env -u GIT_DIR HOME=$(@D)/.foundation-home FOUNDATION_BUILD_CACHE=$(@D)/.foundation-build \
		$(MAKE) -C $(@D) BUILD_DIR=$(@D)/out \
		FOUNDATION=$(HOST_FOUNDATION_SDK)/bin/foundationc-selfhost \
		FOUNDATION_STAGE0=$(HOST_FOUNDATION_SDK)/bin/foundationc \
		FOUNDATION_BUILD=$(HOST_DIR)/bin/foundation \
		CC="$(TARGET_CC)" AR="$(TARGET_AR)" PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)" \
		CFLAGS="$(SINTY_SCHEDULER_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS)"
endef

define SINTY_SCHEDULER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/sinty-schedd $(TARGET_DIR)/usr/libexec/sinty-schedd
	$(INSTALL) -D -m 0644 $(@D)/data/dev.sinty.Scheduler.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/dev.sinty.Scheduler.conf
	$(INSTALL) -D -m 0644 $(@D)/data/dev.sinty.Scheduler.service $(TARGET_DIR)/usr/share/dbus-1/system-services/dev.sinty.Scheduler.service
	$(INSTALL) -D -m 0644 $(@D)/data/dev.sinty.scheduler.policy $(TARGET_DIR)/usr/share/polkit-1/actions/dev.sinty.scheduler.policy
	$(INSTALL) -D -m 0644 $(@D)/data/fsync-heavy.conf $(TARGET_DIR)/usr/share/sinty-scheduler/fsync-heavy.conf
	$(INSTALL) -D -m 0644 $(@D)/data/sinty-schedd.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-schedd.service
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/graphical.target.wants
	ln -sf /usr/lib/systemd/system/sinty-schedd.service $(TARGET_DIR)/usr/lib/systemd/system/graphical.target.wants/sinty-schedd.service
endef

$(eval $(kernel-module))
$(eval $(generic-package))
