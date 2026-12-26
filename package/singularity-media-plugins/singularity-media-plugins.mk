################################################################################
#
# singularity-media-plugins
#
################################################################################

SINGULARITY_MEDIA_PLUGINS_VERSION = 7ef6d4ed02317d2b4303a135b2ee300a3efe058f
SINGULARITY_MEDIA_PLUGINS_SITE = $(call github,singularityos-lab,singularity-media-plugins,$(SINGULARITY_MEDIA_PLUGINS_VERSION))
SINGULARITY_MEDIA_PLUGINS_LICENSE = GPL-3.0+
SINGULARITY_MEDIA_PLUGINS_LICENSE_FILES = LICENSE
SINGULARITY_MEDIA_PLUGINS_DEPENDENCIES = host-pkgconf host-gettext singularity-toolkit

SINGULARITY_MEDIA_PLUGINS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_MEDIA_PLUGINS_DEPENDENCIES += host-rustc
SINGULARITY_MEDIA_PLUGINS_RUST_TARGET = $(subst -,_,$(RUSTC_TARGET_NAME))
SINGULARITY_MEDIA_PLUGINS_NINJA_ENV += \
	CARGO_BUILD_TARGET=$(RUSTC_TARGET_NAME) \
	CARGO_TARGET_$(call UPPERCASE,$(RUSTC_TARGET_NAME))_LINKER=$(TARGET_CC) \
	CC_$(SINGULARITY_MEDIA_PLUGINS_RUST_TARGET)=$(TARGET_CC) \
	AR_$(SINGULARITY_MEDIA_PLUGINS_RUST_TARGET)=$(TARGET_AR)

SINGULARITY_MEDIA_PLUGINS_DEPENDENCIES += host-iride
SINGULARITY_MEDIA_PLUGINS_CONF_OPTS = -Diride=enabled -Dlibrespot=enabled \
	-Dfoundation_plugins=$(@D)/build-foundation

define SINGULARITY_MEDIA_PLUGINS_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,jellyfin,libmedia-jellyfin.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,subsonic,libmedia-subsonic.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,listenbrainz,libmedia-listenbrainz.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,lrclib,libmedia-lrclib.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,musicbrainz,libmedia-musicbrainz.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,spotify,libmedia-spotify.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,nextcloud,libmedia-nextcloud.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,dlna,libmedia-dlna.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,librespot,libmedia-librespot.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,videos/youtube,libvideos-youtube.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,videos/peertube,libvideos-peertube.so)
	$(call SINGULARITY_TOOLKIT_PROGRAM,videos/nextcloud,libvideos-nextcloud.so)
endef
SINGULARITY_MEDIA_PLUGINS_PRE_CONFIGURE_HOOKS += SINGULARITY_MEDIA_PLUGINS_BUILD_FOUNDATION

$(eval $(meson-package))
