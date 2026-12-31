################################################################################
#
# singularity-desktop-data
#
################################################################################

SINGULARITY_DESKTOP_DATA_VERSION = f7882271a551dbb4b1f08a93f9fff9cbb29b9ef2
SINGULARITY_DESKTOP_DATA_SITE = $(call github,singularityos-lab,singularity-desktop,$(SINGULARITY_DESKTOP_DATA_VERSION))
SINGULARITY_DESKTOP_DATA_LICENSE = GPL-3.0+
SINGULARITY_DESKTOP_DATA_LICENSE_FILES = LICENSE

SINGULARITY_DESKTOP_DATA_INSTALL_STAGING = YES

define SINGULARITY_DESKTOP_DATA_FIX_DOCK_DEFAULTS
	$(SED) "s#<default>\\['\\(firefox\\|dev.sinty.files\\).desktop'.*</default>#<default>['dev.sinty.files.desktop', 'dev.sinty.store.desktop', 'dev.sinty.calendar.desktop', 'dev.sinty.edit.desktop', 'dev.sinty.leafs.desktop', 'dev.sinty.calculator.desktop']</default>#" \
		$(@D)/data/dev.sinty.desktop.gschema.xml
endef
SINGULARITY_DESKTOP_DATA_POST_PATCH_HOOKS += SINGULARITY_DESKTOP_DATA_FIX_DOCK_DEFAULTS

define SINGULARITY_DESKTOP_DATA_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 $(@D)/data/dev.sinty.desktop.gschema.xml \
		$(STAGING_DIR)/usr/share/glib-2.0/schemas/dev.sinty.desktop.gschema.xml
endef

define SINGULARITY_DESKTOP_DATA_UNIT
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/user
	sed 's#@BINDIR@#/usr/bin#g; s#@LIBEXECDIR@#/usr/libexec#g' \
		$(@D)/data/systemd/$(1).service.in > $(TARGET_DIR)/usr/lib/systemd/user/$(1).service
endef

define SINGULARITY_DESKTOP_DATA_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/data/dev.sinty.desktop.gschema.xml \
		$(TARGET_DIR)/usr/share/glib-2.0/schemas/dev.sinty.desktop.gschema.xml
	$(INSTALL) -D -m 0644 $(@D)/data/singularity.portal \
		$(TARGET_DIR)/usr/share/xdg-desktop-portal/portals/singularity.portal
	$(INSTALL) -D -m 0644 $(@D)/data/accountsservice/com.singularity.Desktop.xml \
		$(TARGET_DIR)/usr/share/accountsservice/interfaces/com.singularity.Desktop.xml
	$(INSTALL) -D -m 0644 $(@D)/data/icons/hicolor/scalable/apps/emblem-singularity.svg \
		$(TARGET_DIR)/usr/share/icons/hicolor/scalable/apps/emblem-singularity.svg
	$(INSTALL) -D -m 0644 "$$(ls $(@D)/releases/*.json | sort -V | tail -n 1)" \
		$(TARGET_DIR)/usr/share/singularity-desktop/release.json
	$(call SINGULARITY_DESKTOP_DATA_UNIT,singularity-polkit-agent)
	$(call SINGULARITY_DESKTOP_DATA_UNIT,xdg-desktop-portal-singularity)
	cp -r $(@D)/data/icons/hicolor $(TARGET_DIR)/usr/share/icons/
endef

$(eval $(generic-package))
