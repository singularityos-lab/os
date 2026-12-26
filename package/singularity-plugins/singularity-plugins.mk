################################################################################
#
# singularity-plugins
#
################################################################################

SINGULARITY_PLUGINS_VERSION = 8e2e3fbee9f201cb0278a7809e86a4e73e1c1378
SINGULARITY_PLUGINS_SITE = $(call github,singularityos-lab,singularity-plugins,$(SINGULARITY_PLUGINS_VERSION))
SINGULARITY_PLUGINS_LICENSE = GPL-3.0+
SINGULARITY_PLUGINS_LICENSE_FILES = LICENSE

# The code of these plugins is in the shell and in the toolkit, which read the
# descriptions installed here to know which ones there are.
SINGULARITY_PLUGINS_LIST = \
	backups-status \
	caffeine \
	camera-indicator \
	clipboard-history \
	clock-timer-tile \
	colorpicker \
	disk-usage \
	disks-removable \
	downloads-dock \
	emoji-search \
	example-dock \
	exe-icon \
	launcher-entry-dock \
	media-controls \
	mpris-dock \
	notification-test \
	places-dock \
	pomodoro \
	qrcodes \
	quick-notes \
	recent-documents \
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

define SINGULARITY_PLUGINS_INSTALL_TARGET_CMDS
	$(foreach plugin,$(SINGULARITY_PLUGINS_LIST),\
		$(INSTALL) -D -m 0644 $(@D)/$(plugin)/$(plugin).plugin \
			$(TARGET_DIR)/usr/lib/singularity/plugins/$(plugin)/$(plugin).plugin$(sep))
endef

$(eval $(generic-package))
