################################################################################
#
# singularity-shell
#
################################################################################

# Local dev builds from buildroot-build/local.mk _OVERRIDE_SRCDIR (build dir -custom),
# which supersedes this github SITE. Keep the pin for RC/CI (no override present).
SINGULARITY_SHELL_VERSION = 529da619c06b0ab710e1b82cc48fb87bdc2e0ad9
SINGULARITY_SHELL_SITE = $(call github,singularityos-lab,singularity-shell,$(SINGULARITY_SHELL_VERSION))
SINGULARITY_SHELL_LICENSE = GPL-3.0+
SINGULARITY_SHELL_LICENSE_FILES = LICENSE
SINGULARITY_SHELL_INSTALL_STAGING = YES
SINGULARITY_SHELL_DEPENDENCIES = \
	host-foundation \
	host-foundation-build \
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
	libpng

SINGULARITY_SHELL_DEPENDENCIES += host-iride
SINGULARITY_SHELL_CONF_OPTS = -Dbinary=false -Diride=enabled

SINGULARITY_SHELL_PROGRAMS = shell:desktop keyboardreset:keyboard-reset \
	regionpicker:region-picker fancontrol:fan-control markup:markup \
	profiles:profiles recorder:recorder

define SINGULARITY_SHELL_BUILD_PROGRAMS
	mkdir -p $(@D)/foundation-out
	cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config \
		--cflags sit-1 gio-unix-2.0 gdk-pixbuf-2.0 )" && \
	for program in $(SINGULARITY_SHELL_PROGRAMS); do \
		(cd $(@D)/$${program%:*} && \
			$(FOUNDATION_TARGET_ENV) FOUNDATION_REPORT_MEMORY=1 \
			FOUNDATION_SPLIT_LLVM=$$([ "$${program%:*}" = shell ] && echo 1 || echo 0) \
			CFLAGS="$(TARGET_CFLAGS) $$cflags" \
			$(FOUNDATION_TARGET_BUILD) \
			-o $(@D)/foundation-out/singularity-$${program#*:}) || exit 1; \
	done
endef
SINGULARITY_SHELL_POST_BUILD_HOOKS += SINGULARITY_SHELL_BUILD_PROGRAMS

define SINGULARITY_SHELL_INSTALL_PROGRAMS
	for program in $(SINGULARITY_SHELL_PROGRAMS); do \
		name=singularity-$${program#*:}; \
		dir=bin; \
		if test "$$name" = singularity-profiles; then dir=libexec; fi; \
		$(INSTALL) -D -m 0755 $(@D)/foundation-out/$$name \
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
