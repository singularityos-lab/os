################################################################################
#
# singularity-plugins
#
################################################################################

SINGULARITY_PLUGINS_VERSION = cf9260747d6db0b619d371ac14962fcd4d535a11
SINGULARITY_PLUGINS_SITE = $(call github,singularityos-lab,singularity-plugins,$(SINGULARITY_PLUGINS_VERSION))
SINGULARITY_PLUGINS_LICENSE = GPL-3.0+
SINGULARITY_PLUGINS_LICENSE_FILES = LICENSE
SINGULARITY_PLUGINS_DEPENDENCIES = host-foundation host-foundation-build host-pkgconf \
	libsingularity sit libpeas2

SINGULARITY_PLUGINS_LIST = \
	caffeine \
	disk-usage \
	downloads-dock \
	emoji-search \
	example-dock \
	exe-icon \
	launcher-entry-dock \
	media-controls \
	mpris-dock \
	notification-test \
	quick-notes \
	sensors \
	status-monitor \
	tailscale \
	telegram-dock \
	tray-icons \
	wallpapers-bing \
	wallpapers-ocs \
	wallpapers-stock \
	weather \
	workspaces-indicator

define SINGULARITY_PLUGINS_BUILD_CMDS
	cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config --cflags gobject-2.0 )" && \
	for plugin in $(SINGULARITY_PLUGINS_LIST); do \
		(cd $(@D)/$$plugin && $(FOUNDATION_TARGET_ENV) \
			CFLAGS="$(TARGET_CFLAGS) $$cflags" \
			$(FOUNDATION_TARGET_BUILD) --library shared \
			-o $(@D)/build-foundation/$$plugin/lib$$plugin.so) || exit 1; \
	done
endef

define SINGULARITY_PLUGINS_INSTALL_TARGET_CMDS
	$(foreach plugin,$(SINGULARITY_PLUGINS_LIST),\
		$(INSTALL) -D -m 0755 \
			$(@D)/build-foundation/$(plugin)/lib$(plugin).so \
			$(TARGET_DIR)/usr/lib/singularity/plugins/$(plugin)/lib$(plugin).so$(sep)\
		$(INSTALL) -D -m 0644 $(@D)/$(plugin)/$(plugin).plugin \
			$(TARGET_DIR)/usr/lib/singularity/plugins/$(plugin)/$(plugin).plugin$(sep))
endef

$(eval $(generic-package))
