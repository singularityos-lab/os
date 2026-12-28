################################################################################
#
# libfuse2-compat
#
################################################################################

LIBFUSE2_COMPAT_VERSION = fcb1a4601ad9e44a14c0ace0d652430c22bc9cbd
LIBFUSE2_COMPAT_SITE = $(call github,mirkobrombin,libfuse2-compat,$(LIBFUSE2_COMPAT_VERSION))
LIBFUSE2_COMPAT_LICENSE = LGPL-2.1-or-later
LIBFUSE2_COMPAT_LICENSE_FILES = LICENSE
LIBFUSE2_COMPAT_DEPENDENCIES = libfuse3

define LIBFUSE2_COMPAT_BUILD_CMDS
	$(MAKE) $(TARGET_CONFIGURE_OPTS) -C $(@D) all
endef

define LIBFUSE2_COMPAT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/build/libfuse.so.2.9.9 $(TARGET_DIR)/usr/lib/libfuse.so.2.9.9
	ln -sfn libfuse.so.2.9.9 $(TARGET_DIR)/usr/lib/libfuse.so.2
endef

$(eval $(generic-package))
