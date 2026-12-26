################################################################################
#
# singularity-accounts
#
################################################################################

SINGULARITY_ACCOUNTS_VERSION = ef85a31ed51d30295c6f4601def3f98aba703402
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
