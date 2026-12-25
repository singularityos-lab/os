################################################################################
#
# singularity-gestures
#
################################################################################

SINGULARITY_GESTURES_VERSION = 967fb98ee9b54945be21dcf39234d36467beac08
SINGULARITY_GESTURES_SITE = $(call github,singularityos-lab,singularity-gestures,$(SINGULARITY_GESTURES_VERSION))
SINGULARITY_GESTURES_LICENSE = LGPL-2.1+
SINGULARITY_GESTURES_LICENSE_FILES = LICENSE
SINGULARITY_GESTURES_DEPENDENCIES = host-pkgconf host-wayland sdl2 libgles wayland wayland-protocols libxkbcommon gstreamer1 gst1-plugins-base cairo pango

define SINGULARITY_GESTURES_FETCH_RUNTIME
	cd $(@D) && bash scripts/bootstrap-runtime.sh $(BR2_ARCH)
endef
SINGULARITY_GESTURES_PRE_CONFIGURE_HOOKS += SINGULARITY_GESTURES_FETCH_RUNTIME

$(eval $(meson-package))
