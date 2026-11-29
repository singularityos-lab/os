################################################################################
#
# sinty-auto
#
################################################################################

SINTY_AUTO_VERSION = fb39b94223f6bb41fd42366361026e5f3567f7e6
SINTY_AUTO_SITE = https://github.com/singularityos-lab/sinty-auto.git
SINTY_AUTO_SITE_METHOD = git
SINTY_AUTO_LICENSE = GPL-3.0
SINTY_AUTO_LICENSE_FILES = LICENSE
SINTY_AUTO_GOMOD = github.com/singularityos-lab/sinty-auto
SINTY_AUTO_BUILD_TARGETS = cmd/sinty-auto cmd/sinty-auto-usb cmd/sinty-auto-bt

define SINTY_AUTO_GO_VENDOR
	cd $(@D) && env -u GOFLAGS GOPROXY=https://proxy.golang.org,direct GOTOOLCHAIN=local $(HOST_DIR)/bin/go mod vendor
endef
SINTY_AUTO_PRE_BUILD_HOOKS += SINTY_AUTO_GO_VENDOR

define SINTY_AUTO_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/bin/sinty-auto $(TARGET_DIR)/usr/libexec/sinty-auto
	$(INSTALL) -D -m 0755 $(@D)/bin/sinty-auto-usb $(TARGET_DIR)/usr/libexec/sinty-auto-usb
	$(INSTALL) -D -m 0644 $(@D)/packaging/sinty-auto-usb.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-auto-usb.service
	$(INSTALL) -D -m 0755 $(@D)/bin/sinty-auto-bt $(TARGET_DIR)/usr/libexec/sinty-auto-bt
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.Auto.desktop $(TARGET_DIR)/etc/xdg/autostart/dev.sinty.Auto.desktop
	$(INSTALL) -D -m 0644 $(@D)/packaging/dev.sinty.Auto.Car.desktop $(TARGET_DIR)/etc/xdg/autostart/dev.sinty.Auto.Car.desktop
	$(INSTALL) -d $(TARGET_DIR)/etc/systemd/system/graphical.target.wants
	ln -sf ../../../../usr/lib/systemd/system/sinty-auto-usb.service $(TARGET_DIR)/etc/systemd/system/graphical.target.wants/sinty-auto-usb.service
endef

$(eval $(golang-package))
