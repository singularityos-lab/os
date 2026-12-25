################################################################################
#
# xdg-desktop-portal-singularity
#
################################################################################

XDG_DESKTOP_PORTAL_SINGULARITY_VERSION = 32d42ac73a558bfdfb32574d1d1b1659e597155c
XDG_DESKTOP_PORTAL_SINGULARITY_SITE = $(call github,singularityos-lab,xdg-desktop-portal-singularity,$(XDG_DESKTOP_PORTAL_SINGULARITY_VERSION))
XDG_DESKTOP_PORTAL_SINGULARITY_LICENSE = GPL-3.0+
XDG_DESKTOP_PORTAL_SINGULARITY_LICENSE_FILES = LICENSE
XDG_DESKTOP_PORTAL_SINGULARITY_DEPENDENCIES = host-pkgconf host-gettext \
	singularity-toolkit host-wayland pipewire wayland

XDG_DESKTOP_PORTAL_SINGULARITY_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define XDG_DESKTOP_PORTAL_SINGULARITY_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,xdg-desktop-portal-singularity,xdg-desktop-portal-singularity)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-screencast-chooser,singularity-screencast-chooser)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-portal-consent,singularity-portal-consent)
endef
XDG_DESKTOP_PORTAL_SINGULARITY_PRE_CONFIGURE_HOOKS += XDG_DESKTOP_PORTAL_SINGULARITY_BUILD_FOUNDATION

XDG_DESKTOP_PORTAL_SINGULARITY_CONF_OPTS = -Dfoundation_binaries=$(@D)/build-foundation

$(eval $(meson-package))
