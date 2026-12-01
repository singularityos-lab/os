################################################################################
#
# sinty-recovery-ui
#
################################################################################

SINTY_RECOVERY_UI_VERSION = de5ad0eee206c3941649d47d3808c3641870e32c
SINTY_RECOVERY_UI_SITE = https://github.com/singularityos-lab/sinty-recovery.git
SINTY_RECOVERY_UI_SITE_METHOD = git
SINTY_RECOVERY_UI_LICENSE = GPL-3.0-only
SINTY_RECOVERY_UI_LICENSE_FILES = LICENSE
SINTY_RECOVERY_UI_DEPENDENCIES = \
	host-foundation \
	host-foundation-build \
	host-pkgconf \
	singularity-loginui \
	cairo \
	pango

define SINTY_RECOVERY_UI_BUILD_CMDS
	cd $(@D)/ui/cairo && $(FOUNDATION_TARGET_ENV) \
		CFLAGS="$(TARGET_CFLAGS) $$($(PKG_CONFIG_HOST_BINARY) --cflags pangocairo)" \
		$(FOUNDATION_TARGET_BUILD) -o $(@D)/sinty-recovery-ui
endef

define SINTY_RECOVERY_UI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinty-recovery-ui $(TARGET_DIR)/usr/bin/sinty-recovery-ui
endef

$(eval $(generic-package))
