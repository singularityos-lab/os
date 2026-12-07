################################################################################
#
# foundation-fnsh
#
################################################################################

FOUNDATION_FNSH_REVISION = 140ddcb6
FOUNDATION_FNSH_VERSION = fnsh-dev-$(FOUNDATION_FNSH_REVISION)
FOUNDATION_FNSH_SITE = https://github.com/mirkobrombin/foundation-lang/releases/download/$(FOUNDATION_FNSH_VERSION)
FOUNDATION_FNSH_SOURCE = foundation-fnsh-dev-source-verified-pipeline.tar.gz
FOUNDATION_FNSH_GENERATED = foundation-fnsh-buildroot-generated-linux.tar.gz
FOUNDATION_FNSH_EXTRA_DOWNLOADS = $(FOUNDATION_FNSH_GENERATED)
FOUNDATION_FNSH_LICENSE = MIT or Apache-2.0
FOUNDATION_FNSH_LICENSE_FILES = LICENSE-MIT LICENSE-APACHE
FOUNDATION_FNSH_DEPENDENCIES = llvm
FOUNDATION_FNSH_STRIP_COMPONENTS = 0

FOUNDATION_FNSH_PREFIX = /usr/lib/foundation

define FOUNDATION_FNSH_EXTRACT_GENERATED
	mkdir -p $(@D)/generated
	$(call suitable-extractor,$(FOUNDATION_FNSH_GENERATED)) \
		$(FOUNDATION_FNSH_DL_DIR)/$(FOUNDATION_FNSH_GENERATED) | \
		$(TAR) -C $(@D)/generated $(TAR_OPTIONS) -
endef
FOUNDATION_FNSH_POST_EXTRACT_HOOKS += FOUNDATION_FNSH_EXTRACT_GENERATED

define FOUNDATION_FNSH_BUILD_CMDS
	rm -rf $(@D)/out $(@D)/stage
	CC="$(TARGET_CC)" \
	CXX="$(TARGET_CXX)" \
	AR="$(TARGET_AR)" \
	CFLAGS="$(TARGET_CFLAGS)" \
	CXXFLAGS="$(TARGET_CXXFLAGS)" \
	LDFLAGS="$(TARGET_LDFLAGS)" \
	LLVM_INCLUDE=$(STAGING_DIR)/usr/include \
	LLVM_LIBRARY=$(STAGING_DIR)/usr/lib \
	LLVM_DEFINITIONS="$$(sed -n 's/^set(LLVM_DEFINITIONS "\(.*\)")/\1/p' \
		$(STAGING_DIR)/usr/lib/cmake/llvm/LLVMConfig.cmake)" \
	sh $(FOUNDATION_FNSH_PKGDIR)/foundation-fnsh-build \
		$(@D) $(@D)/generated $(@D)/out $(@D)/stage$(FOUNDATION_FNSH_PREFIX)
endef

ifeq ($(BR2_PACKAGE_FOUNDATION_FNSH_BIN_SH),y)
define FOUNDATION_FNSH_INSTALL_BIN_SH
	ln -sf ../lib/foundation/bin/fnsh-sh-compact $(TARGET_DIR)/usr/bin/sh
endef
endif

define FOUNDATION_FNSH_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)$(FOUNDATION_FNSH_PREFIX)
	mkdir -p $(TARGET_DIR)$(FOUNDATION_FNSH_PREFIX) $(TARGET_DIR)/usr/bin
	cp -a $(@D)/stage$(FOUNDATION_FNSH_PREFIX)/. $(TARGET_DIR)$(FOUNDATION_FNSH_PREFIX)/
	for program in fnsh fnsh-sh-compact foundationc foundation-ls; do \
		ln -sf ../lib/foundation/bin/$$program $(TARGET_DIR)/usr/bin/$$program; \
	done
	$(FOUNDATION_FNSH_INSTALL_BIN_SH)
endef

$(eval $(generic-package))
