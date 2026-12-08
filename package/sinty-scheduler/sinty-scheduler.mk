################################################################################
#
# sinty-scheduler
#
################################################################################

SINTY_SCHEDULER_VERSION = 34e106621079604f82aedb501ad99d053438945b
SINTY_SCHEDULER_SITE = $(call github,singularityos-lab,sinty-scheduler,$(SINTY_SCHEDULER_VERSION))
SINTY_SCHEDULER_LICENSE = GPL-2.0
SINTY_SCHEDULER_LICENSE_FILES = LICENSE
SINTY_SCHEDULER_MODULE_SUBDIRS = kmod
SINTY_SCHEDULER_DEPENDENCIES = host-foundation host-foundation-build

define SINTY_SCHEDULER_BUILD_CMDS
	cd $(@D)/sinty-schedd && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-schedd
endef

define SINTY_SCHEDULER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-schedd $(TARGET_DIR)/usr/libexec/sinty-schedd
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
