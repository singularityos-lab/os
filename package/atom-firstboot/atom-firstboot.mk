ATOM_FIRSTBOOT_VERSION = local
ATOM_FIRSTBOOT_SITE = $(BR2_EXTERNAL_SINGULARITY_PATH)/package/atom-firstboot/src
ATOM_FIRSTBOOT_SITE_METHOD = local
ATOM_FIRSTBOOT_LICENSE = GPL-3.0-or-later
ATOM_FIRSTBOOT_DEPENDENCIES = host-foundation host-foundation-build

define ATOM_FIRSTBOOT_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build -o $(@D)/atom-firstboot
endef

define ATOM_FIRSTBOOT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/atom-firstboot $(TARGET_DIR)/usr/bin/atom-firstboot
endef

$(eval $(generic-package))
