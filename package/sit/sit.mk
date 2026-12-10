################################################################################
#
# sit
#
################################################################################

SIT_VERSION = 563a1b4580d794ee1af4d543686fad0ec24be060
SIT_SITE = $(call github,singularityos-lab,sit,$(SIT_VERSION))
SIT_LICENSE = LGPL-2.0+
SIT_LICENSE_FILES = COPYING
SIT_INSTALL_STAGING = YES

SIT_DEPENDENCIES = \
	host-foundation \
	host-pkgconf \
	host-sit \
	giflib \
	graphene \
	jpeg \
	libepoxy \
	libglib2 \
	libpng \
	pango \
	wayland \
	tiff \
	wayland-protocols \
	webp \
	libxkbcommon \
	$(TARGET_NLS_DEPENDENCIES)

SIT_CONF_OPTS = \
	-Dwayland-backend=true \
	-Dbroadway-backend=true \
	-Dbuild-tests=false \
	-Dbuild-testsuite=false \
	-Dbuild-demos=false \
	-Dbuild-examples=false \
	-Dprint-cpdb=disabled \
	-Dvulkan=disabled \
	-Dcloudproviders=disabled \
	-Dsysprof=disabled \
	-Dtracker=disabled \
	-Dcolord=disabled \
	-Dmedia-gstreamer=disabled \
	-Ddocumentation=false \
	-Dscreenshots=false \
	-Dman-pages=false

ifeq ($(BR2_PACKAGE_GOBJECT_INTROSPECTION),y)
SIT_CONF_OPTS += -Dintrospection=enabled
SIT_DEPENDENCIES += gobject-introspection
else
SIT_CONF_OPTS += -Dintrospection=disabled
endif

ifeq ($(BR2_PACKAGE_IRIDE),y)
SIT_CONF_OPTS += -Diride=enabled
SIT_DEPENDENCIES += iride
else
SIT_CONF_OPTS += -Diride=disabled
endif

ifeq ($(BR2_PACKAGE_CUPS),y)
SIT_CONF_OPTS += -Dprint-cups=enabled
SIT_DEPENDENCIES += cups
else
SIT_CONF_OPTS += -Dprint-cups=disabled
endif

define SIT_INSTALL_STAGING_VAPI
	mkdir -p $(HOST_DIR)/share/vala-0.56/vapi
	cp -a $(STAGING_DIR)/usr/share/vala/vapi/sit-1*.vapi $(STAGING_DIR)/usr/share/vala/vapi/sit-1*.deps \
		$(HOST_DIR)/share/vala-0.56/vapi/
endef
SIT_POST_INSTALL_STAGING_HOOKS += SIT_INSTALL_STAGING_VAPI

define SIT_REMOVE_BUILD_ONLY
	rm -f $(TARGET_DIR)/usr/bin/sit-migrate
	rm -rf $(TARGET_DIR)/usr/share/sit-1/migrate
endef
SIT_POST_INSTALL_TARGET_HOOKS += SIT_REMOVE_BUILD_ONLY

define SIT_UPDATE_ICON_CACHE
	[ ! -d $(TARGET_DIR)/usr/share/icons ] || \
		find $(TARGET_DIR)/usr/share/icons -maxdepth 1 -mindepth 1 -type d \
			-exec $(HOST_DIR)/bin/sit-update-icon-cache -q -f -t {} \;
endef
SIT_TARGET_FINALIZE_HOOKS += SIT_UPDATE_ICON_CACHE

SIT_MIGRATE = $(HOST_DIR)/bin/sit-migrate

HOST_SIT_DEPENDENCIES = \
	host-cairo \
	host-foundation \
	host-giflib \
	host-graphene \
	host-harfbuzz \
	host-libdrm \
	host-libepoxy \
	host-libfribidi \
	host-libglib2 \
	host-libjpeg \
	host-libpng \
	host-pango \
	host-pkgconf \
	host-tiff \
	host-webp

HOST_SIT_CONF_OPTS = \
	-Dwayland-backend=false \
	-Dbroadway-backend=true \
	-Dvulkan=disabled \
	-Dmedia-gstreamer=disabled \
	-Dprint-cpdb=disabled \
	-Dprint-cups=disabled \
	-Dcloudproviders=disabled \
	-Dsysprof=disabled \
	-Dtracker=disabled \
	-Dcolord=disabled \
	-Diride=disabled \
	-Dintrospection=disabled \
	-Ddocumentation=false \
	-Dscreenshots=false \
	-Dman-pages=false \
	-Dbuild-demos=false \
	-Dbuild-examples=false \
	-Dbuild-tests=false \
	-Dbuild-testsuite=false

$(eval $(meson-package))
$(eval $(host-meson-package))
