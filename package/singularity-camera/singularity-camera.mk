################################################################################
#
# singularity-camera
#
################################################################################

SINGULARITY_CAMERA_VERSION = b10a4756608d26381db5f4c8e2fe96311a204d06
SINGULARITY_CAMERA_SITE = $(call github,singularityos-lab,singularity-camera,$(SINGULARITY_CAMERA_VERSION))
SINGULARITY_CAMERA_LICENSE = GPL-3.0+
SINGULARITY_CAMERA_LICENSE_FILES = LICENSE
SINGULARITY_CAMERA_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee gstreamer1 gst1-plugins-base libpeas2

SINGULARITY_CAMERA_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_CAMERA_DEPENDENCIES += host-iride
SINGULARITY_CAMERA_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
