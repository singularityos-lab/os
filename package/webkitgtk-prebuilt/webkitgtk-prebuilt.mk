################################################################################
#
# webkitgtk-prebuilt
#
################################################################################

# FIXME: webkitgtk must be part of the build process.

WEBKITGTK_PREBUILT_VERSION = 2.52.3
WEBKITGTK_PREBUILT_ARCH = $(call qstrip,$(BR2_ARCH))
WEBKITGTK_PREBUILT_SOURCE = \
	webkitgtk-prebuilt-$(WEBKITGTK_PREBUILT_VERSION)-$(WEBKITGTK_PREBUILT_ARCH).tar.zst
WEBKITGTK_PREBUILT_SITE = https://github.com/singularityos-lab/webkitgtk-prebuilt/releases/download/v$(WEBKITGTK_PREBUILT_VERSION)
WEBKITGTK_PREBUILT_LICENSE = LGPL-2.0+, BSD-2-Clause
WEBKITGTK_PREBUILT_INSTALL_STAGING = YES

WEBKITGTK_PREBUILT_DEPENDENCIES = \
	host-vala \
	enchant harfbuzz icu jpeg libegl libepoxy libgcrypt libsecret \
	libsoup3 libtasn1 libxml2 libxslt sqlite webp woff2 \
	host-sit sit libgbm libdrm libsystemd-shim

WEBKITGTK_PREBUILT_FOREIGN = \
	usr/include/loginui.h \
	usr/lib/libloginui.a \
	usr/lib/pkgconfig/singularity-loginui.pc

define WEBKITGTK_PREBUILT_DROP_FOREIGN
	$(foreach f,$(WEBKITGTK_PREBUILT_FOREIGN),rm -f $(@D)/staging/$(f) $(@D)/target/$(f)$(sep))
endef
WEBKITGTK_PREBUILT_POST_EXTRACT_HOOKS += WEBKITGTK_PREBUILT_DROP_FOREIGN

define WEBKITGTK_PREBUILT_INSTALL_STAGING_CMDS
	cp -a $(@D)/staging/. $(STAGING_DIR)/
	$(SIT_MIGRATE) $(STAGING_DIR)/usr/include/webkitgtk-6.0 \
		$(STAGING_DIR)/usr/lib/pkgconfig/webkitgtk*-6.0.pc
	mkdir -p $(HOST_DIR)/share/vala-0.56/vapi
	cp -a $(WEBKITGTK_PREBUILT_PKGDIR)/vapi/. $(HOST_DIR)/share/vala-0.56/vapi/
endef

define WEBKITGTK_PREBUILT_INSTALL_TARGET_CMDS
	cp -a $(@D)/target/. $(TARGET_DIR)/
endef

$(eval $(generic-package))
