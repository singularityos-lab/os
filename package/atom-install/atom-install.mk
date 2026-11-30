################################################################################
# atom-install
################################################################################
# The disk installer the graphical installer spawns by name. Built from the local
# source in this directory: every disk operation is an exact argv, so a device path
# can never be re-split or interpreted by a shell.
ATOM_INSTALL_VERSION = local
ATOM_INSTALL_SITE = $(BR2_EXTERNAL_SINGULARITY_PATH)/package/atom-install
ATOM_INSTALL_SITE_METHOD = local
ATOM_INSTALL_LICENSE = GPL-3.0-or-later
ATOM_INSTALL_DEPENDENCIES = host-foundation host-foundation-build

define ATOM_INSTALL_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build -o $(@D)/atom-install
endef

define ATOM_INSTALL_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/atom-install $(TARGET_DIR)/usr/bin/atom-install
endef

$(eval $(generic-package))
