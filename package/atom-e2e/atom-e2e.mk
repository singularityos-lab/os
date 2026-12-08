################################################################################
#
# atom-e2e
#
################################################################################

ATOM_E2E_VERSION = local
ATOM_E2E_SITE = $(BR2_EXTERNAL_SINGULARITY_PATH)/package/atom-e2e/src
ATOM_E2E_SITE_METHOD = local
ATOM_E2E_LICENSE = GPL-3.0-only
ATOM_E2E_DEPENDENCIES = host-foundation host-foundation-build

define ATOM_E2E_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) -o $(@D)/atom-e2e
endef

define ATOM_E2E_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/atom-e2e $(TARGET_DIR)/usr/libexec/atom-e2e
endef

$(eval $(generic-package))
