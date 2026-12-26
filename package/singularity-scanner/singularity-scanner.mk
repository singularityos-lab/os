################################################################################
#
# singularity-scanner
#
################################################################################

SINGULARITY_SCANNER_VERSION = cd84614920ce1c6f60fff822bb50f2369cfe3d17
SINGULARITY_SCANNER_SITE = $(call github,singularityos-lab,singularity-scanner,$(SINGULARITY_SCANNER_VERSION))
SINGULARITY_SCANNER_LICENSE = GPL-3.0+
SINGULARITY_SCANNER_LICENSE_FILES = LICENSE
SINGULARITY_SCANNER_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit cairo sane-backends

SINGULARITY_SCANNER_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_SCANNER_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-scanner,singularity-scanner)
endef
SINGULARITY_SCANNER_PRE_CONFIGURE_HOOKS += SINGULARITY_SCANNER_BUILD_FOUNDATION

SINGULARITY_SCANNER_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-scanner

$(eval $(meson-package))
