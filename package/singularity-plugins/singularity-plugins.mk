################################################################################
#
# singularity-plugins
#
################################################################################

SINGULARITY_PLUGINS_VERSION = e3b960900f4f4017671c2d7a4044e84fde48db04
SINGULARITY_PLUGINS_SITE = $(call github,singularityos-lab,singularity-plugins,$(SINGULARITY_PLUGINS_VERSION))
SINGULARITY_PLUGINS_LICENSE = GPL-3.0+
SINGULARITY_PLUGINS_LICENSE_FILES = LICENSE
SINGULARITY_PLUGINS_DEPENDENCIES = host-foundation host-foundation-build host-pkgconf \
	libsingularity sit libpeas2

# These load in applications; the shell carries the code of all the others, which
# install only their descriptions.
SINGULARITY_PLUGINS_APP_LIST = exe-icon

SINGULARITY_PLUGINS_SHELL_LIST = \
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

define SINGULARITY_PLUGINS_BUILD_CMDS
	(cd $(@D) && $(FOUNDATION_TARGET_ENV) sh $(BR2_EXTERNAL_SINGULARITY_PATH)/package/singularity-plugins/plugin-storage \
		$(@D)/build-foundation/storage $(SINGULARITY_PLUGINS_APP_LIST))
	(cd $(@D)/build-foundation/storage && $(FOUNDATION_TARGET_ENV) \
		$(FOUNDATION_TARGET_BUILD) --library static -o $(@D)/build-foundation/libstorage.a)
	cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config --cflags gobject-2.0 )" && \
	(cd $(@D) && $(FOUNDATION_TARGET_ENV) \
		CFLAGS="$(TARGET_CFLAGS) $$cflags" \
		LIBS="$(@D)/build-foundation/libstorage.a" \
		FOUNDATION_JOBS=$(PARALLEL_JOBS) \
		bash $(BR2_EXTERNAL_SINGULARITY_PATH)/package/foundation/build-workspace \
			$(BUILD_DIR)/.singularity-plugins plugins $(SINGULARITY_PLUGINS_APP_LIST))
endef

define SINGULARITY_PLUGINS_INSTALL_TARGET_CMDS
	$(foreach plugin,$(SINGULARITY_PLUGINS_APP_LIST),\
		$(INSTALL) -D -m 0755 \
			$(@D)/build-foundation/$(plugin)/lib$(plugin).so \
			$(TARGET_DIR)/usr/lib/singularity/plugins/$(plugin)/lib$(plugin).so$(sep))
	$(foreach plugin,$(SINGULARITY_PLUGINS_APP_LIST) $(SINGULARITY_PLUGINS_SHELL_LIST),\
		$(INSTALL) -D -m 0644 $(@D)/$(plugin)/$(plugin).plugin \
			$(TARGET_DIR)/usr/lib/singularity/plugins/$(plugin)/$(plugin).plugin$(sep))
endef

$(eval $(generic-package))
