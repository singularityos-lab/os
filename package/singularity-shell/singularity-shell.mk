################################################################################
#
# singularity-shell
#
################################################################################

# Local dev builds from buildroot-build/local.mk _OVERRIDE_SRCDIR (build dir -custom),
# which supersedes this github SITE. Keep the pin for RC/CI (no override present).
SINGULARITY_SHELL_VERSION = 203e3976463e2401d66035a7850758d36dc20ac5
SINGULARITY_SHELL_SITE = $(call github,singularityos-lab,singularity-shell,$(SINGULARITY_SHELL_VERSION))
SINGULARITY_SHELL_LICENSE = GPL-3.0+
SINGULARITY_SHELL_LICENSE_FILES = LICENSE
SINGULARITY_SHELL_INSTALL_STAGING = YES
SINGULARITY_SHELL_DEPENDENCIES = \
	singularity-toolkit \
	host-pkgconf \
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
	libpng \
	libxkbcommon \
	vulkan-loader \
	freetype \
	harfbuzz \
	fontconfig \
	jpeg \
	webp \
	udev

SINGULARITY_SHELL_DEPENDENCIES += host-iride
SINGULARITY_SHELL_CONF_OPTS = -Dbinary=false -Diride=enabled

SINGULARITY_SHELL_TOOLS = keyboardreset:keyboard-reset \
	regionpicker:region-picker fancontrol:fan-control markup:markup \
	profiles:profiles recorder:recorder
SINGULARITY_SHELL_PROGRAMS = shell:desktop $(SINGULARITY_SHELL_TOOLS)

define SINGULARITY_SHELL_BUILD_PROGRAMS
	$(foreach program,$(SINGULARITY_SHELL_PROGRAMS),\
		$(call SINGULARITY_TOOLKIT_PROGRAM,$(word 1,$(subst :, ,$(program))),singularity-$(word 2,$(subst :, ,$(program))))$(sep))
endef
SINGULARITY_SHELL_POST_BUILD_HOOKS += SINGULARITY_SHELL_BUILD_PROGRAMS

define SINGULARITY_SHELL_INSTALL_PROGRAMS
	for program in $(SINGULARITY_SHELL_PROGRAMS); do \
		name=singularity-$${program#*:}; \
		dir=bin; \
		if test "$$name" = singularity-profiles; then dir=libexec; fi; \
		$(INSTALL) -D -m 0755 $(@D)/build-foundation/$$name \
			$(1)/usr/$$dir/$$name || exit 1; \
	done
	ln -f $(1)/usr/bin/singularity-desktop \
		$(1)/usr/libexec/singularity-wallpaper-import
endef

define SINGULARITY_SHELL_INSTALL_TARGET_PROGRAMS
	$(call SINGULARITY_SHELL_INSTALL_PROGRAMS,$(TARGET_DIR))
endef
SINGULARITY_SHELL_POST_INSTALL_TARGET_HOOKS += SINGULARITY_SHELL_INSTALL_TARGET_PROGRAMS

define SINGULARITY_SHELL_INSTALL_STAGING_PROGRAMS
	$(call SINGULARITY_SHELL_INSTALL_PROGRAMS,$(STAGING_DIR))
endef
SINGULARITY_SHELL_POST_INSTALL_STAGING_HOOKS += SINGULARITY_SHELL_INSTALL_STAGING_PROGRAMS

$(eval $(meson-package))
