################################################################################
#
# foundation-build
#
################################################################################

# Foundation Build resolves the packages a project depends on from the
# registry, by the digests its lock file pins. Built from source with the
# compiler of the SDK.
FOUNDATION_BUILD_VERSION = ee67004c81394a2da46616a199ea145635c2deac
FOUNDATION_BUILD_SITE = $(call github,mirkobrombin,foundation-build,$(FOUNDATION_BUILD_VERSION))
FOUNDATION_BUILD_LICENSE = MIT or Apache-2.0
FOUNDATION_BUILD_LICENSE_FILES = LICENSE-MIT LICENSE-APACHE
HOST_FOUNDATION_BUILD_DEPENDENCIES = host-foundation

define HOST_FOUNDATION_BUILD_BUILD_CMDS
	cd $(@D) && PATH=$(BR_PATH) HOME=$(@D)/.foundation-home CC="$(HOSTCC_NOCCACHE)" \
		$(HOST_DIR)/bin/foundationc build . -o $(@D)/foundation \
			--triple "$(shell $(HOSTCC_NOCCACHE) -dumpmachine)" --sysroot / \
			--cc $(HOST_DIR)/bin/clang.br_real
	cd $(@D) && PATH=$(BR_PATH) HOME=$(@D)/.foundation-home \
		./foundation package prepare . --compiler $(HOST_DIR)/bin/foundationc
endef

define HOST_FOUNDATION_BUILD_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/foundation $(HOST_DIR)/bin/foundation
endef

$(eval $(host-generic-package))
