################################################################################
#
# sinty-windows
#
################################################################################

SINTY_WINDOWS_VERSION = $(SINTY_VIRTUALIZATION_VERSION)
SINTY_WINDOWS_SITE = $(SINTY_VIRTUALIZATION_SITE)
SINTY_WINDOWS_SUBDIR = sinty-windows
SINTY_WINDOWS_LICENSE = GPL-3.0-only
SINTY_WINDOWS_LICENSE_FILES = LICENSE
SINTY_WINDOWS_DEPENDENCIES = host-pkgconf host-vala libsingularity libgtk4 libgee gdk-pixbuf

$(eval $(meson-package))
