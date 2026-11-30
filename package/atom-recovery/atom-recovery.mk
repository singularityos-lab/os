ATOM_RECOVERY_VERSION = 92e3a2fdc638debbbbca09a86e9a1a8425c45c79
ATOM_RECOVERY_SITE = https://github.com/singularityos-lab/sinty-recovery.git
ATOM_RECOVERY_SITE_METHOD = git
ATOM_RECOVERY_GIT_SUBMODULES = YES
ATOM_RECOVERY_LICENSE = GPL-3.0-only
ATOM_RECOVERY_LICENSE_FILES = LICENSE
ATOM_RECOVERY_DEPENDENCIES = host-foundation host-foundation-build openssl

define ATOM_RECOVERY_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		--link ssl --link crypto -o $(@D)/atom-recovery
	cd $(@D)/pind && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build \
		-o $(@D)/sinty-pind
endef

define ATOM_RECOVERY_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/atom-recovery $(TARGET_DIR)/usr/bin/atom-recovery
	$(INSTALL) -D -m 0755 $(@D)/sinty-pind $(TARGET_DIR)/usr/libexec/sinty-pind
	$(INSTALL) -D -m 0755 $(ATOM_RECOVERY_PKGDIR)/sinty-policy-setup $(TARGET_DIR)/usr/libexec/sinty-policy-setup
endef

$(eval $(generic-package))
