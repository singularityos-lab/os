################################################################################
#
# singularity-plugins
#
################################################################################

SINGULARITY_PLUGINS_VERSION = e644904fc451cfb7da162b955b618891dde7d50b
SINGULARITY_PLUGINS_SITE = $(call github,singularityos-lab,singularity-plugins,$(SINGULARITY_PLUGINS_VERSION))
SINGULARITY_PLUGINS_LICENSE = GPL-3.0+
SINGULARITY_PLUGINS_LICENSE_FILES = LICENSE
SINGULARITY_PLUGINS_DEPENDENCIES = host-foundation host-foundation-build \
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
	$(foreach plugin,$(SINGULARITY_PLUGINS_LIST),\
		cd $(@D)/$(plugin) && $(FOUNDATION_TARGET_ENV) \
			$(FOUNDATION_TARGET_BUILD) --library shared \
			-o $(@D)/build-foundation/$(plugin)/lib$(plugin).so$(sep))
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
