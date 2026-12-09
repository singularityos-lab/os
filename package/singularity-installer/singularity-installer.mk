################################################################################
#
# singularity-installer
#
################################################################################

# Local dev builds from buildroot-build/local.mk _OVERRIDE_SRCDIR (build dir -custom),
# which supersedes this github SITE. Keep the pin for RC/CI (no override present).
SINGULARITY_INSTALLER_VERSION = cb7040bcf912781089c2818a74ccc09c267a0cb8
SINGULARITY_INSTALLER_SITE = $(call github,singularityos-lab,singularity-installer,$(SINGULARITY_INSTALLER_VERSION))
SINGULARITY_INSTALLER_LICENSE = GPL-3.0+
SINGULARITY_INSTALLER_LICENSE_FILES = LICENSE
SINGULARITY_INSTALLER_DEPENDENCIES = host-pkgconf host-vala libsingularity sit libgee json-glib libxml2

SINGULARITY_INSTALLER_DEPENDENCIES += host-iride
SINGULARITY_INSTALLER_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
