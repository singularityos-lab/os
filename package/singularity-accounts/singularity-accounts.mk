################################################################################
#
# singularity-accounts
#
################################################################################

SINGULARITY_ACCOUNTS_VERSION = 87c3ddbcccd210ec9d7f64080d1dfb42c18a078a
SINGULARITY_ACCOUNTS_SITE = $(call github,singularityos-lab,singularity-accounts,$(SINGULARITY_ACCOUNTS_VERSION))
SINGULARITY_ACCOUNTS_LICENSE = GPL-3.0+
SINGULARITY_ACCOUNTS_LICENSE_FILES = LICENSE
SINGULARITY_ACCOUNTS_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit libfuse3 libsecret fotone

SINGULARITY_ACCOUNTS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_ACCOUNTS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-accounts,singularity-accounts)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-accounts-signin,singularity-accounts-signin)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-cloud-mount,singularity-cloud-mount)
endef
SINGULARITY_ACCOUNTS_PRE_CONFIGURE_HOOKS += SINGULARITY_ACCOUNTS_BUILD_FOUNDATION

SINGULARITY_ACCOUNTS_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary_dir=$(@D)/build-foundation

$(eval $(meson-package))
