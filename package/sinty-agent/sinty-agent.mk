################################################################################
#
# sinty-agent
#
################################################################################

SINTY_AGENT_VERSION = f2a72320ace537f55ac85454bc7395b81a92bafb
SINTY_AGENT_SITE = $(call github,singularityos-lab,sinty-agent,$(SINTY_AGENT_VERSION))
SINTY_AGENT_LICENSE = GPL-3.0
SINTY_AGENT_LICENSE_FILES = LICENSE
SINTY_AGENT_DEPENDENCIES = host-foundation host-foundation-build \
	libglib2 libsoup3 libsecret wayland zlib

define SINTY_AGENT_BUILD_CMDS
	mkdir -p $(@D)/out/bin
	cd $(@D)/sinty && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link gio-2.0 --link gobject-2.0 --link glib-2.0 \
		--link soup-3.0 --link secret-1 -o $(@D)/out/bin/sinty
	cd $(@D)/sinty-agent && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link gio-2.0 --link gobject-2.0 --link glib-2.0 -o $(@D)/out/bin/sinty-agent
	cd $(@D)/sinty-agentd && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link gio-2.0 --link gobject-2.0 --link glib-2.0 \
		--link soup-3.0 --link z -o $(@D)/out/bin/sinty-agentd
	cd $(@D)/sinty-agent-bridge && $(FOUNDATION_TARGET_ENV) \
		$(FOUNDATION_TARGET_BUILD) --static -o $(@D)/out/bin/sinty-agent-bridge
endef

define SINTY_AGENT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty $(TARGET_DIR)/usr/bin/sinty
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty-agent $(TARGET_DIR)/usr/bin/sinty-agent
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty-agentd $(TARGET_DIR)/usr/libexec/sinty-agentd
	$(INSTALL) -D -m 0755 $(@D)/out/bin/sinty-agent-bridge $(TARGET_DIR)/usr/libexec/sinty-agent-bridge
	$(INSTALL) -D -m 0644 $(@D)/data/dev.sinty.Agent.service \
		$(TARGET_DIR)/usr/share/dbus-1/services/dev.sinty.Agent.service
	$(INSTALL) -d $(TARGET_DIR)/usr/share/singularity/tour
	$(INSTALL) -m 0644 $(@D)/data/tour/*.slide \
		$(TARGET_DIR)/usr/share/singularity/tour/
	rm -rf $(TARGET_DIR)/usr/share/sinty-agent/docs
	$(INSTALL) -d $(TARGET_DIR)/usr/share/sinty-agent
	cp -r $(@D)/data/docs $(TARGET_DIR)/usr/share/sinty-agent/docs
endef

$(eval $(generic-package))
