################################################################################
#
# cpak
#
################################################################################

CPAK_VERSION = 2bb1cb5c72b0cd985f18018810fca95ae4d4ea28
CPAK_SITE = $(call github,containerpak,cpak,$(CPAK_VERSION))
CPAK_LICENSE = LGPL-2.1
CPAK_LICENSE_FILES = LICENSE
CPAK_GOMOD = github.com/mirkobrombin/cpak
CPAK_BUILD_TARGETS = cmd/cpak-storaged
CPAK_GO_ENV = CGO_ENABLED=0
CPAK_RELEASE = 2.14.27
CPAK_TAGS = cpak_ui_builtin
CPAK_LDFLAGS = \
	-X main.version=$(CPAK_RELEASE) \
	-X main.selfUpdateMode=managed

CPAK_SLIRP_VERSION = v1.3.5
CPAK_SLIRP_BINARY = slirp4netns-$(call qstrip,$(BR2_ARCH))
CPAK_EXTRA_DOWNLOADS = \
	https://github.com/rootless-containers/slirp4netns/releases/download/$(CPAK_SLIRP_VERSION)/$(CPAK_SLIRP_BINARY)

define CPAK_BUILD_MAIN
	cd $(@D) && $(HOST_GO_TARGET_ENV) $(CPAK_GO_ENV) $(GO_BIN) build -v $(CPAK_BUILD_OPTS) \
		-o $(@D)/bin/cpak $(CPAK_GOMOD)
endef
CPAK_POST_BUILD_HOOKS += CPAK_BUILD_MAIN

define CPAK_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/bin/cpak $(TARGET_DIR)/usr/local/bin/cpak
	$(INSTALL) -D -m 0755 $(@D)/bin/cpak-storaged $(TARGET_DIR)/usr/local/bin/cpak-storaged
	$(INSTALL) -D -m 0755 $(CPAK_DL_DIR)/$(CPAK_SLIRP_BINARY) $(TARGET_DIR)/usr/local/bin/cpak-slirp4netns
	mkdir -p $(TARGET_DIR)/usr/bin
	ln -sf /usr/local/bin/cpak $(TARGET_DIR)/usr/bin/cpak
	sed 's|@SERVICEDIR@||' $(@D)/pkg/systemauthority/assets/it.cpak.SystemAuthority1.conf > $(@D)/authority.conf
	$(INSTALL) -D -m 0644 $(@D)/authority.conf $(TARGET_DIR)/etc/dbus-1/system.d/it.cpak.SystemAuthority1.conf
	sed 's|@BINARY@|/usr/local/bin/cpak|' $(@D)/pkg/systemauthority/assets/cpak-system-authority.service > $(@D)/authority.unit
	$(INSTALL) -D -m 0644 $(@D)/authority.unit $(TARGET_DIR)/etc/systemd/system/cpak-system-authority.service
	sed 's|@BINARY@|/usr/local/bin/cpak|' $(@D)/pkg/systemauthority/assets/it.cpak.SystemAuthority1.service > $(@D)/authority.service
	$(INSTALL) -D -m 0644 $(@D)/authority.service \
		$(TARGET_DIR)/usr/local/share/dbus-1/system-services/it.cpak.SystemAuthority1.service
	$(INSTALL) -D -m 0644 $(@D)/pkg/systemauthority/assets/it.cpak.system.policy \
		$(TARGET_DIR)/usr/share/polkit-1/actions/it.cpak.system.policy
endef

$(eval $(golang-package))
