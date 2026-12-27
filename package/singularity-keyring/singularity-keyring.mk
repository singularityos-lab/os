################################################################################
#
# singularity-keyring
#
################################################################################

SINGULARITY_KEYRING_VERSION = eafe16ed39789f38a4f84e7d479e1e9145c2c62e
SINGULARITY_KEYRING_SITE = $(call github,singularityos-lab,singularity-keyring,$(SINGULARITY_KEYRING_VERSION))
SINGULARITY_KEYRING_LICENSE = GPL-3.0+
SINGULARITY_KEYRING_LICENSE_FILES = LICENSE
SINGULARITY_KEYRING_DEPENDENCIES = host-pkgconf host-gettext \
	singularity-toolkit libgcrypt libsodium

SINGULARITY_KEYRING_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_KEYRING_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-keyring,singularity-keyring)
endef
SINGULARITY_KEYRING_PRE_CONFIGURE_HOOKS += SINGULARITY_KEYRING_BUILD_FOUNDATION

SINGULARITY_KEYRING_CONF_OPTS = -Dfoundation_binary=$(@D)/build-foundation/singularity-keyring

$(eval $(meson-package))
