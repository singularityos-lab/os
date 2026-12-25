################################################################################
#
# singularity-installer
#
################################################################################

SINGULARITY_INSTALLER_VERSION = b1e0f5dae8f6193ae3cedf3b3fc6071c68553133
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
