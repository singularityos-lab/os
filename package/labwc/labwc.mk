################################################################################
#
# labwc
#
################################################################################

LABWC_VERSION = 1760fd3f4608495c6310dd5d6d4f53f3f4f02d21
LABWC_SITE = $(call github,singularityos-lab,labwc,$(LABWC_VERSION))
LABWC_LICENSE = GPL-2.0
LABWC_LICENSE_FILES = LICENSE
LABWC_DEPENDENCIES = \
	host-pkgconf \
	wlroots020 \
	wayland \
	wayland-protocols \
	libxml2 \
	cairo \
	pango \
	libglib2 \
	libdrm \
	libinput \
	libxkbcommon \
	librsvg \
	libpng \
	lcms2 \
	libxcb \
	xcb-util-wm \
	xwayland

LABWC_SCENEFX_VERSION = 37ccd723bef49e6891156ffafce8f549f01446cc
LABWC_EXTRA_DOWNLOADS = \
	https://github.com/wlrfx/scenefx/archive/$(LABWC_SCENEFX_VERSION).tar.gz

define LABWC_EXTRACT_SCENEFX
	if [ ! -f $(@D)/subprojects/scenefx/meson.build ]; then \
		{ [ -f $(LABWC_DL_DIR)/$(LABWC_SCENEFX_VERSION).tar.gz ] || \
			{ mkdir -p $(LABWC_DL_DIR) && \
			$(call qstrip,$(BR2_WGET)) -O $(LABWC_DL_DIR)/$(LABWC_SCENEFX_VERSION).tar.gz.tmp $(LABWC_EXTRA_DOWNLOADS) && \
			mv $(LABWC_DL_DIR)/$(LABWC_SCENEFX_VERSION).tar.gz.tmp $(LABWC_DL_DIR)/$(LABWC_SCENEFX_VERSION).tar.gz; }; } && \
		rm -rf $(@D)/subprojects/scenefx && \
		mkdir -p $(@D)/subprojects/scenefx && \
		$(call suitable-extractor,$(LABWC_SCENEFX_VERSION).tar.gz) \
			$(LABWC_DL_DIR)/$(LABWC_SCENEFX_VERSION).tar.gz | \
			$(TAR) --strip-components=1 -C $(@D)/subprojects/scenefx $(TAR_OPTIONS) - && \
		for p in $$(sed -n 's/^diff_files *= *//p' $(@D)/subprojects/scenefx.wrap | tr ',' ' '); do \
			patch -d $(@D)/subprojects/scenefx -p1 < $(@D)/subprojects/packagefiles/$$p || exit 1; \
		done; \
	fi
endef
LABWC_PRE_CONFIGURE_HOOKS += LABWC_EXTRACT_SCENEFX

LABWC_CONF_OPTS = \
	-Dxwayland=enabled \
	-Dman-pages=disabled \
	-Dicon=disabled \
	-Dicc=enabled

$(eval $(meson-package))
