################################################################################
#
# iride
#
################################################################################

IRIDE_VERSION = f3ad2816991630361e6c2688f9b4f656ec0cdbb5
IRIDE_SITE = $(call github,singularityos-lab,iride,$(IRIDE_VERSION))
IRIDE_LICENSE = GPL-3.0-only
IRIDE_LICENSE_FILES = LICENSE
IRIDE_INSTALL_STAGING = YES
IRIDE_DEPENDENCIES = gdk-pixbuf host-foundation host-iride host-pkgconf libglib2
IRIDE_LOADERS_DIR = lib/gdk-pixbuf-2.0/2.10.0/loaders

IRIDE_FOUNDATION_OPTS = \
	FOUNDATION=$(HOST_FOUNDATION_SDK)/bin/foundationc-selfhost \
	FOUNDATION_STAGE0=$(HOST_FOUNDATION_SDK)/bin/foundationc \
	PKG_CONFIG="$(PKG_CONFIG_HOST_BINARY)"

define IRIDE_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) $(IRIDE_FOUNDATION_OPTS) \
		FOUNDATION_BACKEND=$(if $(BR2_x86_64),forge,c) \
		CC="$(TARGET_CC)" AR="$(TARGET_AR)" CFLAGS="$(TARGET_CFLAGS)" \
		LDFLAGS="$(TARGET_LDFLAGS)" BUILD_DIR=$(@D)/build DESTDIR=$(@D)/out PREFIX= \
		install-lib install-pixbuf
endef

define IRIDE_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 $(@D)/out/include/libiride.h $(STAGING_DIR)/usr/include/libiride.h
	$(INSTALL) -D -m 0755 $(@D)/out/lib/libiride.so $(STAGING_DIR)/usr/lib/libiride.so
	$(INSTALL) -D -m 0644 $(@D)/out/share/vala/vapi/libiride.vapi $(STAGING_DIR)/usr/share/vala/vapi/libiride.vapi
endef

define IRIDE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/lib/libiride.so $(TARGET_DIR)/usr/lib/libiride.so
	$(INSTALL) -D -m 0755 $(@D)/out/$(IRIDE_LOADERS_DIR)/libpixbufloader-iride.so \
		$(TARGET_DIR)/usr/$(IRIDE_LOADERS_DIR)/libpixbufloader-iride.so
	$(INSTALL) -D -m 0644 $(@D)/out/share/mime/packages/dev.sinty.iride.xml \
		$(TARGET_DIR)/usr/share/mime/packages/dev.sinty.iride.xml
endef

HOST_IRIDE_DEPENDENCIES = host-cairo host-foundation host-foundation-build \
	host-gdk-pixbuf host-libglib2 host-pkgconf host-sit host-zlib

define HOST_IRIDE_BUILD_CMDS
	mkdir -p $(@D)/.foundation-home
	$(HOST_MAKE_ENV) env -u GIT_DIR HOME=$(@D)/.foundation-home FOUNDATION_BUILD_CACHE=$(@D)/.foundation-build \
		$(MAKE) -C $(@D) $(IRIDE_FOUNDATION_OPTS) FOUNDATION_BUILD=$(HOST_DIR)/bin/foundation \
		FOUNDATION_BACKEND=$(if $(filter x86_64,$(HOSTARCH)),forge,c) \
		CC="$(HOSTCC_NOCCACHE)" AR="$(HOSTAR)" CFLAGS="$(HOST_CFLAGS)" LDFLAGS="$(HOST_LDFLAGS)" \
		BUILD_DIR=$(@D)/build DESTDIR=$(@D)/out PREFIX= install-cli install-pixbuf
endef

define HOST_IRIDE_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/bin/iride $(HOST_DIR)/bin/iride
	$(INSTALL) -D -m 0755 $(@D)/out/$(IRIDE_LOADERS_DIR)/libpixbufloader-iride.so \
		$(HOST_DIR)/$(IRIDE_LOADERS_DIR)/libpixbufloader-iride.so
endef

$(eval $(generic-package))
$(eval $(host-generic-package))
