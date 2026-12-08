################################################################################
#
# sinty-crypto
#
################################################################################

SINTY_CRYPTO_VERSION = 38c2dc447527e804bec75324806078359314cae7
SINTY_CRYPTO_SITE = $(call github,singularityos-lab,sinty-crypto,$(SINTY_CRYPTO_VERSION))
SINTY_CRYPTO_LICENSE = GPL-3.0-only
SINTY_CRYPTO_LICENSE_FILES = LICENSE
SINTY_CRYPTO_INSTALL_STAGING = YES
SINTY_CRYPTO_DEPENDENCIES = host-foundation host-foundation-build linux-pam openssl

define SINTY_CRYPTO_BUILD_CMDS
	mkdir -p $(@D)/out
	cd $(@D)/sintykey && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/out/sintykey
	cd $(@D)/sintykey-tpm && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/out/sintykey-tpm
	cd $(@D)/pam_sinty && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--library shared -o $(@D)/pam_sinty.so
	cd $(@D)/libsintykey && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--library shared -o $(@D)/libsintykey.so.1
	cd $(@D)/libsintykey && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--library static -o $(@D)/libsintykey.a
endef

define SINTY_CRYPTO_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/sintykey $(TARGET_DIR)/usr/bin/sintykey
	$(INSTALL) -D -m 0755 $(@D)/out/sintykey-tpm $(TARGET_DIR)/usr/libexec/sintykey-tpm
	$(INSTALL) -D -m 0755 $(@D)/pam_sinty.so $(TARGET_DIR)/usr/lib/security/pam_sinty.so
	$(INSTALL) -D -m 0755 $(@D)/libsintykey.so.1 $(TARGET_DIR)/usr/lib/libsintykey.so.1
	ln -sf libsintykey.so.1 $(TARGET_DIR)/usr/lib/libsintykey.so
endef

define SINTY_CRYPTO_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0755 $(@D)/libsintykey.so.1 $(STAGING_DIR)/usr/lib/libsintykey.so.1
	ln -sf libsintykey.so.1 $(STAGING_DIR)/usr/lib/libsintykey.so
	$(INSTALL) -D -m 0644 $(@D)/libsintykey.a $(STAGING_DIR)/usr/lib/libsintykey.a
	$(INSTALL) -D -m 0644 $(@D)/libsintykey/native/libsintykey.h $(STAGING_DIR)/usr/include/libsintykey.h
	$(INSTALL) -D -m 0644 $(@D)/libsintykey/sintykey.vapi $(STAGING_DIR)/usr/share/vala/vapi/sintykey.vapi
endef

$(eval $(generic-package))
