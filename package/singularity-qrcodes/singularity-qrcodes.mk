################################################################################
#
# singularity-qrcodes
#
################################################################################

SINGULARITY_QRCODES_VERSION = b957bae6548d4a8dc2ee384ec4cd428a816595c9
SINGULARITY_QRCODES_SITE = $(call github,singularityos-lab,singularity-qrcodes,$(SINGULARITY_QRCODES_VERSION))
SINGULARITY_QRCODES_LICENSE = GPL-3.0+
SINGULARITY_QRCODES_LICENSE_FILES = LICENSE
SINGULARITY_QRCODES_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit zbar gstreamer1 gst1-plugins-base

SINGULARITY_QRCODES_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_QRCODES_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-qrcodes,singularity-qrcodes)
endef
SINGULARITY_QRCODES_PRE_CONFIGURE_HOOKS += SINGULARITY_QRCODES_BUILD_FOUNDATION

SINGULARITY_QRCODES_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-qrcodes

$(eval $(meson-package))
