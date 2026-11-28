################################################################################
#
# sinty-home
#
################################################################################

SINTY_HOME_VERSION = 8c0a0e440e26b6e1a19261867195739182610fa1
SINTY_HOME_SITE = https://github.com/singularityos-lab/sinty-home.git
SINTY_HOME_SITE_METHOD = git
SINTY_HOME_LICENSE = GPL-3.0
SINTY_HOME_LICENSE_FILES = LICENSE
SINTY_HOME_GOMOD = github.com/singularityos-lab/sinty-home
SINTY_HOME_BUILD_TARGETS = cmd/sinty-homed

define SINTY_HOME_GO_VENDOR
	cd $(@D) && env -u GOFLAGS GOPROXY=https://proxy.golang.org,direct GOTOOLCHAIN=local $(HOST_DIR)/bin/go mod vendor
endef
SINTY_HOME_PRE_BUILD_HOOKS += SINTY_HOME_GO_VENDOR

define SINTY_HOME_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/bin/sinty-homed $(TARGET_DIR)/usr/libexec/sinty-homed
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-homed.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-homed.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.Home1.service $(TARGET_DIR)/usr/share/dbus-1/system-services/dev.sinty.Home1.service
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.Home1.conf $(TARGET_DIR)/usr/share/dbus-1/system.d/dev.sinty.Home1.conf
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.Home1.policy $(TARGET_DIR)/usr/share/polkit-1/actions/dev.sinty.Home1.policy
	$(INSTALL) -d $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants
	ln -sf ../../../../usr/lib/systemd/system/sinty-homed.service $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/sinty-homed.service
endef

$(eval $(golang-package))
