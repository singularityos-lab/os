################################################################################
# ush -- USH permission broker + dsh developer shell (Foundation, singularityos-lab/ush).
# ush-broker is spawned from the desktop session (singularity-session desktop),
# NOT a systemd-user unit (Sinty has no systemd --user); this package installs
# only the binaries.
################################################################################
USH_VERSION = cdf2eede56c3d6e3fa83dbc0b4d9d3d5c1574baa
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
endef

define USH_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/ush $(TARGET_DIR)/usr/bin/ush
	$(INSTALL) -D -m 0755 $(@D)/build/ush-broker $(TARGET_DIR)/usr/bin/ush-broker
	$(INSTALL) -D -m 0644 $(@D)/build/ush-chown-shim.so \
		$(TARGET_DIR)/usr/lib/ush/ush-chown-shim.so
	ln -sf ush $(TARGET_DIR)/usr/bin/dsh
endef

$(eval $(generic-package))
