################################################################################
#
# singularity-shell
#
################################################################################

# Local dev builds from buildroot-build/local.mk _OVERRIDE_SRCDIR (build dir -custom),
# which supersedes this github SITE. Keep the pin for RC/CI (no override present).
SINGULARITY_SHELL_VERSION = 63ec67c4cd8fed61fb7bb2853cc34eaba46fc696
SINGULARITY_SHELL_SITE = $(call github,singularityos-lab,singularity-shell,$(SINGULARITY_SHELL_VERSION))
# The shell builds against the sources of its toolkit and library, which its
# lock pins by digest under libsinty-own beside the package.
SINGULARITY_SHELL_LIBSINTY_VERSION = 0d1e3a817e1c86d2dee31865a074e6c6887a528a
SINGULARITY_SHELL_SIT_VERSION = f7d5e21aa198e9845506299d56fd24e69ca16dd5
SINGULARITY_SHELL_EXTRA_DOWNLOADS = \
	$(call github,singularityos-lab,libsinty,$(SINGULARITY_SHELL_LIBSINTY_VERSION))/libsinty-$(SINGULARITY_SHELL_LIBSINTY_VERSION).tar.gz \
	$(call github,singularityos-lab,sit,$(SINGULARITY_SHELL_SIT_VERSION))/sit-$(SINGULARITY_SHELL_SIT_VERSION).tar.gz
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

define SINGULARITY_SHELL_EXTRACT_SOURCES
	rm -rf $(BUILD_DIR)/libsinty-own
	mkdir -p $(BUILD_DIR)/libsinty-own/repo $(BUILD_DIR)/libsinty-own/sit
	$(TAR) xzf $(SINGULARITY_SHELL_DL_DIR)/libsinty-$(SINGULARITY_SHELL_LIBSINTY_VERSION).tar.gz \
		--strip-components=1 -C $(BUILD_DIR)/libsinty-own/repo
	$(TAR) xzf $(SINGULARITY_SHELL_DL_DIR)/sit-$(SINGULARITY_SHELL_SIT_VERSION).tar.gz \
		--strip-components=1 -C $(BUILD_DIR)/libsinty-own/sit
endef
SINGULARITY_SHELL_POST_EXTRACT_HOOKS += SINGULARITY_SHELL_EXTRACT_SOURCES

define SINGULARITY_SHELL_BUILD_PROGRAMS
	mkdir -p $(@D)/foundation-out
	cflags="$$( $(TARGET_MAKE_ENV) $(HOST_DIR)/bin/pkg-config \
		--cflags sit-1 gio-unix-2.0 gdk-pixbuf-2.0 )" && \
	(cd $(@D) && $(FOUNDATION_TARGET_ENV) FOUNDATION_REPORT_MEMORY=1 \
		FOUNDATION_SDK_ROOT=$(or $(FOUNDATION_VERIFY_SDK),$(HOST_FOUNDATION_SDK)) \
		CFLAGS="$(TARGET_CFLAGS) $$cflags" \
		bash $(BR2_EXTERNAL_SINGULARITY_PATH)/package/foundation/build-workspace \
			$(BUILD_DIR)/.singularity-shell shell shell:desktop) && \
	(cd $(@D) && $(FOUNDATION_TARGET_ENV) FOUNDATION_REPORT_MEMORY=1 \
		CFLAGS="$(TARGET_CFLAGS) $$cflags" FOUNDATION_JOBS=$(PARALLEL_JOBS) \
		bash $(BR2_EXTERNAL_SINGULARITY_PATH)/package/foundation/build-workspace \
			$(BUILD_DIR)/.singularity-shell tools $(SINGULARITY_SHELL_TOOLS))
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
	rm -rf $(TARGET_DIR)/usr/share/sit/icons
	mkdir -p $(TARGET_DIR)/usr/share/sit/icons
	cp -r $(BUILD_DIR)/libsinty-own/sit/foundation/sit/icons/. \
		$(TARGET_DIR)/usr/share/sit/icons/
	test -f $(TARGET_DIR)/usr/share/sit/icons/switch-on-symbolic.svg
endef
SINGULARITY_SHELL_POST_INSTALL_TARGET_HOOKS += SINGULARITY_SHELL_INSTALL_TARGET_PROGRAMS

define SINGULARITY_SHELL_INSTALL_STAGING_PROGRAMS
	$(call SINGULARITY_SHELL_INSTALL_PROGRAMS,$(STAGING_DIR))
endef
SINGULARITY_SHELL_POST_INSTALL_STAGING_HOOKS += SINGULARITY_SHELL_INSTALL_STAGING_PROGRAMS

$(eval $(meson-package))
