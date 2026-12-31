################################################################################
#
# foundation-fnsh
#
################################################################################

FOUNDATION_FNSH_VERSION = 1.7.10
FOUNDATION_FNSH_SITE = $(call github,mirkobrombin,foundation-lang,v$(FOUNDATION_FNSH_VERSION))
FOUNDATION_FNSH_LICENSE = MIT or Apache-2.0
FOUNDATION_FNSH_LICENSE_FILES = LICENSE-MIT LICENSE-APACHE
FOUNDATION_FNSH_DEPENDENCIES = host-foundation host-foundation-build llvm zlib

FOUNDATION_FNSH_PREFIX = /usr/lib/foundation

FOUNDATION_FNSH_FOUNDATION_SDK = $(HOST_FOUNDATION_SDK)

define FOUNDATION_FNSH_BUILD_CMDS
	$(FOUNDATION_TARGET_ENV) \
	FOUNDATION_TARGET_BUILD=$(BR2_EXTERNAL_SINGULARITY_PATH)/package/foundation/foundation-target-build \
	CXX="$(TARGET_CXX)" \
	CXXFLAGS="$(TARGET_CXXFLAGS)" \
	LLVM_INCLUDE=$(STAGING_DIR)/usr/include \
	LLVM_LIBRARY=$(STAGING_DIR)/usr/lib \
	LLVM_DEFINITIONS="$$(sed -n 's/^set(LLVM_DEFINITIONS "\(.*\)")/\1/p' \
		$(STAGING_DIR)/usr/lib/cmake/llvm/LLVMConfig.cmake)" \
	sh $(FOUNDATION_FNSH_PKGDIR)/foundation-fnsh-build \
		$(@D) $(@D)/out $(@D)/stage$(FOUNDATION_FNSH_PREFIX)
endef

ifeq ($(BR2_PACKAGE_FOUNDATION_FNSH_BIN_SH),y)
define FOUNDATION_FNSH_INSTALL_BIN_SH
	ln -sf ../lib/foundation/bin/fnsh-sh-compact $(TARGET_DIR)/usr/bin/sh
endef
FOUNDATION_FNSH_TARGET_FINALIZE_HOOKS += FOUNDATION_FNSH_INSTALL_BIN_SH
endif

define FOUNDATION_FNSH_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)$(FOUNDATION_FNSH_PREFIX)
	mkdir -p $(TARGET_DIR)$(FOUNDATION_FNSH_PREFIX) $(TARGET_DIR)/usr/bin
	cp -a $(@D)/stage$(FOUNDATION_FNSH_PREFIX)/. $(TARGET_DIR)$(FOUNDATION_FNSH_PREFIX)/
	for program in fnsh fnsh-sh-compact foundationc foundation-ls; do \
		ln -sf ../lib/foundation/bin/$$program $(TARGET_DIR)/usr/bin/$$program; \
	done
endef

$(eval $(generic-package))
