################################################################################
#
# sinty-recovery-ui
#
################################################################################

SINTY_RECOVERY_UI_VERSION = 79a4704660f6a155340d2a3adaf77284857df597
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
	pango \
	gdk-pixbuf \
	wayland

# libloginui is a static archive without a pkg-config file: these are the
# libraries it needs, as singularity-loginui builds it.
SINTY_RECOVERY_UI_LOGINUI_LIBS = \
	pangocairo pango gdk-pixbuf-2.0 gio-2.0 gobject-2.0 glib-2.0 \
	wayland-client cairo

# The toolkit it uses is written for the released compiler.
SINTY_RECOVERY_UI_FOUNDATION_SDK = $(HOST_FOUNDATION_SDK)

define SINTY_RECOVERY_UI_BUILD_CMDS
	cd $(@D)/sinty-recovery-ui && $(FOUNDATION_TARGET_ENV) \
		CFLAGS="$(TARGET_CFLAGS) $$($(PKG_CONFIG_HOST_BINARY) --cflags pangocairo)" \
		LIBS="$$($(PKG_CONFIG_HOST_BINARY) --libs $(SINTY_RECOVERY_UI_LOGINUI_LIBS))" \
		$(FOUNDATION_TARGET_BUILD) -o $(@D)/build/sinty-recovery-ui
endef

define SINTY_RECOVERY_UI_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-recovery-ui $(TARGET_DIR)/usr/bin/sinty-recovery-ui
endef

$(eval $(generic-package))
