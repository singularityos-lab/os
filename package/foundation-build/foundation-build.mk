################################################################################
#
# foundation-build
#
################################################################################

# Foundation Build resolves the packages a project depends on from the
# registry, by the digests its lock file pins. Built from source with the
# compiler of the SDK.
FOUNDATION_BUILD_VERSION = 0fd6359029b003fbd5eed9bca313c0f1a416a6f6
FOUNDATION_BUILD_SITE = $(call github,mirkobrombin,foundation-build,$(FOUNDATION_BUILD_VERSION))
FOUNDATION_BUILD_LICENSE = MIT or Apache-2.0
FOUNDATION_BUILD_LICENSE_FILES = LICENSE-MIT LICENSE-APACHE
HOST_FOUNDATION_BUILD_DEPENDENCIES = host-foundation

define HOST_FOUNDATION_BUILD_BUILD_CMDS
	cd $(@D) && PATH=$(BR_PATH) HOME=$(@D)/.foundation-home CC="$(HOSTCC)" \
		$(HOST_DIR)/bin/foundationc build . -o $(@D)/foundation
endef

define HOST_FOUNDATION_BUILD_INSTALL_CMDS
	$(INSTALL) -D -m 0755 $(@D)/foundation $(HOST_DIR)/bin/foundation
endef

$(eval $(host-generic-package))
