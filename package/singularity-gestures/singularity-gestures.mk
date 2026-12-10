################################################################################
#
# singularity-gestures
#
################################################################################

SINGULARITY_GESTURES_VERSION = 8ae69b05bf2657f7d74cd40553999aa08b8aa8df
SINGULARITY_GESTURES_SITE = $(call github,singularityos-lab,singularity-gestures,$(SINGULARITY_GESTURES_VERSION))
SINGULARITY_GESTURES_LICENSE = LGPL-2.1+
SINGULARITY_GESTURES_LICENSE_FILES = LICENSE
SINGULARITY_GESTURES_DEPENDENCIES = host-pkgconf host-wayland sit sdl2 libgles wayland libxkbcommon gstreamer1 gst1-plugins-base cairo pango

define SINGULARITY_GESTURES_FETCH_RUNTIME
	cd $(@D) && bash scripts/bootstrap-runtime.sh $(BR2_ARCH)
endef
SINGULARITY_GESTURES_PRE_CONFIGURE_HOOKS += SINGULARITY_GESTURES_FETCH_RUNTIME

$(eval $(meson-package))
