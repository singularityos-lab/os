ATOM_RECOVERY_VERSION = 1525b771aaac37ff83e5c0b3a222e2846c1721fe
ATOM_RECOVERY_SITE = https://github.com/singularityos-lab/sinty-recovery.git
ATOM_RECOVERY_SITE_METHOD = git
ATOM_RECOVERY_GIT_SUBMODULES = YES
ATOM_RECOVERY_LICENSE = GPL-3.0-only
ATOM_RECOVERY_LICENSE_FILES = LICENSE
ATOM_RECOVERY_DEPENDENCIES = host-foundation host-foundation-build openssl

define ATOM_RECOVERY_BUILD_CMDS
	cd $(@D)/atom-recovery && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		--link ssl --link crypto -o $(@D)/build/atom-recovery
	cd $(@D)/sinty-pind && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/build/sinty-pind
endef

define ATOM_RECOVERY_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/atom-recovery $(TARGET_DIR)/usr/bin/atom-recovery
	$(INSTALL) -D -m 0755 $(@D)/build/sinty-pind $(TARGET_DIR)/usr/libexec/sinty-pind
endef

$(eval $(generic-package))
