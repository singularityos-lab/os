################################################################################
#
# singularity-app-installer
#
################################################################################

SINGULARITY_APP_INSTALLER_VERSION = f0439cbe85a8c95394c811ef5248afd4e35c29bd
SINGULARITY_APP_INSTALLER_SITE = $(call github,singularityos-lab,singularity-app-installer,$(SINGULARITY_APP_INSTALLER_VERSION))
SINGULARITY_APP_INSTALLER_LICENSE = GPL-3.0
SINGULARITY_APP_INSTALLER_LICENSE_FILES = LICENSE
SINGULARITY_APP_INSTALLER_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit xz zlib zstd

define SINGULARITY_APP_INSTALLER_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-app-installer,singularity-app-installer)
endef
SINGULARITY_APP_INSTALLER_PRE_CONFIGURE_HOOKS += SINGULARITY_APP_INSTALLER_BUILD_FOUNDATION

SINGULARITY_APP_INSTALLER_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-app-installer

$(eval $(meson-package))
