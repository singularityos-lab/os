################################################################################
#
# vt-sit
#
################################################################################

VT_SIT_VERSION = 86a93b6feaec9894c2dc7aaed6fa5984eabb1225
VT_SIT_SITE = $(call github,mirkobrombin,foundation-vt,$(VT_SIT_VERSION))
VT_SIT_LICENSE = MIT or Apache-2.0
VT_SIT_LICENSE_FILES = LICENSE-MIT LICENSE-APACHE
VT_SIT_INSTALL_STAGING = YES
VT_SIT_DEPENDENCIES = host-foundation host-foundation-build sit cairo pango libglib2

# The toolkit it uses is written for the released compiler.
VT_SIT_FOUNDATION_SDK = $(HOST_FOUNDATION_SDK)

define VT_SIT_BUILD_CMDS
	cd $(@D)/sit && $(FOUNDATION_TARGET_ENV) \
		CFLAGS="$(TARGET_CFLAGS) -I$(STAGING_DIR)/usr/include/glib-2.0 -I$(STAGING_DIR)/usr/lib/glib-2.0/include" \
		$(FOUNDATION_TARGET_BUILD) \
		--library shared -o $(@D)/libvt_sit.so.1
endef

define VT_SIT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/libvt_sit.so.1 $(TARGET_DIR)/usr/lib/libvt_sit.so.1
endef

define VT_SIT_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0755 $(@D)/libvt_sit.so.1 $(STAGING_DIR)/usr/lib/libvt_sit.so.1
	ln -sf libvt_sit.so.1 $(STAGING_DIR)/usr/lib/libvt_sit.so
	$(INSTALL) -D -m 0644 $(@D)/sit/native/vt-sit.h $(STAGING_DIR)/usr/include/vt-sit.h
	$(INSTALL) -D -m 0644 $(@D)/sit/pkgconfig/vt-sit.pc $(STAGING_DIR)/usr/lib/pkgconfig/vt-sit.pc
	$(INSTALL) -D -m 0644 $(@D)/sit/vapi/vt-sit.vapi $(STAGING_DIR)/usr/share/vala/vapi/vt-sit.vapi
	$(INSTALL) -D -m 0644 $(@D)/sit/vapi/vt-sit.deps $(STAGING_DIR)/usr/share/vala/vapi/vt-sit.deps
endef

$(eval $(generic-package))
