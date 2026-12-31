################################################################################
#
# foundation
#
################################################################################

# The Foundation SDK, as released: the compiler runs on the build machine and
# emits C, which each package then compiles for the target with the cross
# toolchain and the runtime sources the SDK carries.
FOUNDATION_VERSION = 1.7.10
FOUNDATION_HOST_ARCH = $(if $(filter aarch64 arm64,$(HOSTARCH)),aarch64,x86_64)
FOUNDATION_SOURCE = foundation-$(FOUNDATION_VERSION)-linux-$(FOUNDATION_HOST_ARCH).tar.gz
FOUNDATION_SITE = https://github.com/mirkobrombin/foundation-lang/releases/download/v$(FOUNDATION_VERSION)
FOUNDATION_LICENSE = MIT or Apache-2.0
FOUNDATION_LICENSE_FILES = LICENSE-MIT LICENSE-APACHE

HOST_FOUNDATION_RELEASE = $(HOST_DIR)/opt/foundation
HOST_FOUNDATION_SDK = $(HOST_FOUNDATION_RELEASE)

# The SDK carries its runtime already compiled for the build machine, and the C
# backend takes it whatever the C compiler builds for. A build for another
# architecture goes without it and compiles the runtime from its sources.

# The compiler emits target objects itself; Clang and lld link them.
HOST_FOUNDATION_DEPENDENCIES = host-clang host-lld

define HOST_FOUNDATION_INSTALL_CMDS
	rm -rf $(HOST_FOUNDATION_RELEASE)
	mkdir -p $(HOST_FOUNDATION_RELEASE) $(HOST_DIR)/bin
	cp -a $(@D)/. $(HOST_FOUNDATION_RELEASE)/
	$(if $(filter $(BR2_ARCH),$(HOSTARCH)),,rm -rf $(HOST_FOUNDATION_RELEASE)/runtime/native)
	printf '#!/bin/sh\nexec %s/bin/foundationc "$$@"\n' $(HOST_FOUNDATION_RELEASE) > $(HOST_DIR)/bin/foundationc
	chmod 0755 $(HOST_DIR)/bin/foundationc
endef

# The script that builds a Foundation package for the target. Packages run
# it from this tree, so a change to it reaches every build at once.
FOUNDATION_TARGET_BUILD = sh $(BR2_EXTERNAL_SINGULARITY_PATH)/package/foundation/foundation-target-build

# The compiler for the target: the one a package asks for with <PKG>_FOUNDATION_SDK,
# else the one a verification build was given, else the released one.
FOUNDATION_TARGET_SDK = $(or $($(PKG)_FOUNDATION_SDK),$(FOUNDATION_VERIFY_SDK),$(HOST_FOUNDATION_SDK))

# The part of the compiler that writes the machine code.
FOUNDATION_TARGET_BACKEND = forge
FOUNDATION_HOST_BACKEND = $(if $(filter x86_64,$(HOSTARCH)),forge,llvm)

# What a package passes to foundation-target-build to build for the target.
FOUNDATION_TARGET_ENV = \
	PATH=$(BR_PATH) \
	HOME=$(@D)/.foundation-home \
	XDG_CACHE_HOME=$(BUILD_DIR)/.foundation-cache \
	FOUNDATION_BUILD_CACHE=$(BUILD_DIR)/.foundation-build \
	FOUNDATION_SDK_ROOT=$(FOUNDATION_TARGET_SDK) \
	FOUNDATION_TRIPLE=$(GNU_TARGET_NAME) \
	FOUNDATION_BACKEND=$(FOUNDATION_TARGET_BACKEND) \
	FOUNDATION_SYSROOT=$(STAGING_DIR) \
	FOUNDATION_CLANG=$(HOST_DIR)/bin/clang \
	CC="$(TARGET_CC)" \
	AR="$(TARGET_AR)" \
	CFLAGS="$(TARGET_CFLAGS)" \
	LDFLAGS="$(TARGET_LDFLAGS)" \
	STRIP="$(TARGET_STRIP)"

# What a package passes to foundation-target-build to build a program that
# runs on the build machine, such as a tool a target install step runs.
FOUNDATION_HOST_ENV = \
	PATH=/usr/sbin:/usr/bin:/sbin:/bin \
	FOUNDATION_CLI=$(HOST_DIR)/bin/foundation \
	HOME=$(@D)/.foundation-home \
	FOUNDATION_BUILD_CACHE=$(@D)/.foundation-host-build \
	FOUNDATION_SDK_ROOT=$(HOST_FOUNDATION_SDK) \
	FOUNDATION_BACKEND=$(FOUNDATION_HOST_BACKEND) \
	CC="$(HOSTCC_NOCCACHE)" \
	CFLAGS="$(HOST_CFLAGS)" \
	LDFLAGS="$(HOST_LDFLAGS)" \
	STRIP=true

$(eval $(host-generic-package))
