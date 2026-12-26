################################################################################
#
# singularity-installer
#
################################################################################

SINGULARITY_INSTALLER_VERSION = 35c3ac50d243be4067d5c8d492756be1636cc6af
SINGULARITY_INSTALLER_SITE = $(call github,singularityos-lab,singularity-installer,$(SINGULARITY_INSTALLER_VERSION))
SINGULARITY_INSTALLER_LICENSE = GPL-3.0+
SINGULARITY_INSTALLER_LICENSE_FILES = LICENSE
SINGULARITY_INSTALLER_DEPENDENCIES = host-pkgconf host-iride \
	singularity-toolkit libsingularity

define SINGULARITY_INSTALLER_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-installer,singularity-installer)
endef
SINGULARITY_INSTALLER_PRE_CONFIGURE_HOOKS += SINGULARITY_INSTALLER_BUILD_FOUNDATION

SINGULARITY_INSTALLER_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-installer

$(eval $(meson-package))
