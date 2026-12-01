ATOM_RECOVERY_VERSION = de5ad0eee206c3941649d47d3808c3641870e32c
ATOM_RECOVERY_SITE = https://github.com/singularityos-lab/sinty-recovery.git
ATOM_RECOVERY_SITE_METHOD = git
ATOM_RECOVERY_GIT_SUBMODULES = YES
ATOM_RECOVERY_LICENSE = GPL-3.0-only
ATOM_RECOVERY_LICENSE_FILES = LICENSE
ATOM_RECOVERY_DEPENDENCIES = host-foundation host-foundation-build openssl

define ATOM_RECOVERY_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link ssl --link crypto -o $(@D)/atom-recovery
	cd $(@D)/pind && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/sinty-pind
endef

define ATOM_RECOVERY_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/atom-recovery $(TARGET_DIR)/usr/bin/atom-recovery
	$(INSTALL) -D -m 0755 $(@D)/sinty-pind $(TARGET_DIR)/usr/libexec/sinty-pind
	$(INSTALL) -D -m 0755 $(ATOM_RECOVERY_PKGDIR)/sinty-policy-setup $(TARGET_DIR)/usr/libexec/sinty-policy-setup
endef

$(eval $(generic-package))
