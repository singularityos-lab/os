################################################################################
#
# singularity-files
#
################################################################################

SINGULARITY_FILES_VERSION = 61e0bba7e60b4be513ca0393da163b2de1969720
SINGULARITY_FILES_SITE = $(call github,singularityos-lab,singularity-files,$(SINGULARITY_FILES_VERSION))
SINGULARITY_FILES_LICENSE = GPL-3.0+
SINGULARITY_FILES_LICENSE_FILES = LICENSE
SINGULARITY_FILES_INSTALL_STAGING = YES
SINGULARITY_FILES_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit libarchive

SINGULARITY_FILES_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_FILES_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-files,singularity-files)
	$(call SINGULARITY_TOOLKIT_PROGRAM,card,libsingularity-files-card.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,plugins/video-thumbnails,libvideo-thumbnails.so)
endef
SINGULARITY_FILES_PRE_CONFIGURE_HOOKS += SINGULARITY_FILES_BUILD_FOUNDATION

SINGULARITY_FILES_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-files \
	-Dfoundation_card=$(@D)/build-foundation/libsingularity-files-card.so \
	-Dfoundation_video_thumbnails=$(@D)/build-foundation/libvideo-thumbnails.so

$(eval $(meson-package))
