################################################################################
# ush -- USH permission broker + dsh developer shell (Foundation, singularityos-lab/ush).
# ush-broker is spawned from the desktop session (singularity-session desktop),
# NOT a systemd-user unit (Sinty has no systemd --user); this package installs
# only the binaries.
################################################################################
USH_VERSION = d0159a9466239c3dce57b9288bd89f8fcd86a477
USH_SITE = $(call github,singularityos-lab,ush,$(USH_VERSION))
USH_LICENSE = GPL-3.0-or-later
USH_LICENSE_FILES = LICENSE
USH_DEPENDENCIES = host-foundation host-foundation-build

define USH_BUILD_CMDS
	cd $(@D)/ush && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/ush
	cd $(@D)/ush-broker && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/ush-broker
	$(TARGET_CC) -shared -fPIC -O2 -o $(@D)/build/ush-chown-shim.so \
		$(@D)/native/ush-chown-shim.c
	cd $(@D)/ush && $(FOUNDATION_HOST_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/host/ush
endef

USH_HOST_CA_BUNDLE = $(firstword $(wildcard \
	/etc/ssl/certs/ca-certificates.crt \
	/etc/pki/tls/certs/ca-bundle.crt \
	/etc/ssl/cert.pem))

USH_GUEST_TOOLS = perm cpak run restart dsh bwrap pkg apt apt-get apt-cache \
	apt-mark dpkg dpkg-reconfigure systemctl scan guard quarantine code git

define USH_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/ush $(TARGET_DIR)/usr/bin/ush
	$(INSTALL) -D -m 0755 $(@D)/build/ush-broker $(TARGET_DIR)/usr/bin/ush-broker
	$(INSTALL) -D -m 0644 $(@D)/build/ush-chown-shim.so \
		$(TARGET_DIR)/usr/lib/ush/ush-chown-shim.so
	ln -sf ush $(TARGET_DIR)/usr/bin/dsh
	mkdir -p $(TARGET_DIR)/usr/lib/ush/bin
	for tool in $(USH_GUEST_TOOLS); do \
		ln -sf ../../../bin/ush $(TARGET_DIR)/usr/lib/ush/bin/$$tool; \
	done
	rm -rf $(TARGET_DIR)/usr/share/ush/tools
	SSL_CERT_FILE=$(USH_HOST_CA_BUNDLE) \
		$(@D)/host/ush --bake-tools $(TARGET_DIR)/usr/share/ush/tools \
		--arch $(call qstrip,$(BR2_ARCH))
endef

$(eval $(generic-package))
