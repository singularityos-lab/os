################################################################################
#
# singularity-music
#
################################################################################

SINGULARITY_MUSIC_VERSION = 38f65e31cd49fbf3f1f0fed4fa46ab23dbe6d155
SINGULARITY_MUSIC_SITE = $(call github,singularityos-lab,singularity-music,$(SINGULARITY_MUSIC_VERSION))
SINGULARITY_MUSIC_LICENSE = GPL-3.0+
SINGULARITY_MUSIC_LICENSE_FILES = LICENSE
SINGULARITY_MUSIC_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee gstreamer1 gst1-plugins-base libsoup3

SINGULARITY_MUSIC_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_MUSIC_DEPENDENCIES += host-iride
SINGULARITY_MUSIC_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
