################################################################################
#
# singularity-camera
#
################################################################################

SINGULARITY_CAMERA_VERSION = 1dc77ee506d243b10ebe0c0283a70c393402c1aa
SINGULARITY_CAMERA_SITE = $(call github,singularityos-lab,singularity-camera,$(SINGULARITY_CAMERA_VERSION))
SINGULARITY_CAMERA_LICENSE = GPL-3.0+
SINGULARITY_CAMERA_LICENSE_FILES = LICENSE
SINGULARITY_CAMERA_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit gstreamer1 gst1-plugins-base

SINGULARITY_CAMERA_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_CAMERA_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-camera,singularity-camera)
endef
SINGULARITY_CAMERA_PRE_CONFIGURE_HOOKS += SINGULARITY_CAMERA_BUILD_FOUNDATION

SINGULARITY_CAMERA_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-camera

$(eval $(meson-package))
