################################################################################
#
# singularity-shell
#
################################################################################

# Local dev builds from buildroot-build/local.mk _OVERRIDE_SRCDIR (build dir -custom),
# which supersedes this github SITE. Keep the pin for RC/CI (no override present).
SINGULARITY_SHELL_VERSION = 03417840553f2aa3b0e16fe6ddd9130530370b47
SINGULARITY_SHELL_SITE = $(call github,singularityos-lab,singularity-shell,$(SINGULARITY_SHELL_VERSION))
SINGULARITY_SHELL_LICENSE = GPL-3.0+
SINGULARITY_SHELL_LICENSE_FILES = LICENSE
SINGULARITY_SHELL_INSTALL_STAGING = YES
SINGULARITY_SHELL_DEPENDENCIES = \
	host-foundation \
	host-foundation-build \
	host-pkgconf \
	host-vala \
	host-wayland \
	gobject-introspection \
	libsingularity \
	singularity-loginui \
	gsettings-desktop-schemas \
	sit \
	iride \
	openssl \
	gstreamer1 \
	gst1-plugins-base \
	gtksourceview \
	poppler \
	upower \
	pulseaudio \
	gnome-online-accounts \
	polkit \
	linux-pam \
	libxcrypt \
	libsoup3 \
	json-glib \
	libpeas2 \
	libdbusmenu \
	at-spi2-core \
	tracker \
	libgudev \
	libgee \
	wayland \
	libxcb \
	libpng

SINGULARITY_SHELL_DEPENDENCIES += host-iride
SINGULARITY_SHELL_CONF_OPTS = -Dbinary=false -Diride=enabled

define SINGULARITY_SHELL_BUILD_PROGRAM
	cd $(@D)/foundation/shell && \
		cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config \
			--cflags sit-1 gio-unix-2.0 gdk-pixbuf-2.0 )" && \
		$(FOUNDATION_TARGET_ENV) FOUNDATION_REPORT_MEMORY=1 \
		CFLAGS="$(TARGET_CFLAGS) $$cflags" \
		$(FOUNDATION_TARGET_BUILD) -o $(@D)/foundation-out/singularity-desktop
endef
SINGULARITY_SHELL_POST_BUILD_HOOKS += SINGULARITY_SHELL_BUILD_PROGRAM

define SINGULARITY_SHELL_INSTALL_PROGRAM
	$(INSTALL) -D -m 0755 $(@D)/foundation-out/singularity-desktop \
		$(TARGET_DIR)/usr/bin/singularity-desktop
endef
SINGULARITY_SHELL_POST_INSTALL_TARGET_HOOKS += SINGULARITY_SHELL_INSTALL_PROGRAM

define SINGULARITY_SHELL_INSTALL_STAGING_PROGRAM
	$(INSTALL) -D -m 0755 $(@D)/foundation-out/singularity-desktop \
		$(STAGING_DIR)/usr/bin/singularity-desktop
endef
SINGULARITY_SHELL_POST_INSTALL_STAGING_HOOKS += SINGULARITY_SHELL_INSTALL_STAGING_PROGRAM

$(eval $(meson-package))
