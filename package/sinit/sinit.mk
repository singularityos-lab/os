################################################################################
# sinit
################################################################################
# Pin the exact Atom revision used to validate this image.
SINIT_VERSION = a3f852378e9d2ffe80fe12f2685ce4e77674f5b6
SINIT_SITE = https://github.com/singularityos-lab/atom.git
SINIT_SITE_METHOD = git
SINIT_GIT_SUBMODULES = YES
SINIT_LICENSE = GPL-3.0-or-later
SINIT_LICENSE_FILES = LICENSE
SINIT_DEPENDENCIES = host-foundation host-foundation-build

# Process 1 is linked statically: it must start whatever state the libraries
# of the image are in.
define SINIT_BUILD_CMDS
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(HOST_DIR)/bin/foundation-target-build --static -o $(@D)/sinit
endef

# Install to /usr/lib/sinit/sinit and wire the multicall symlinks by argv[0].
# init= on the kernel cmdline points at /usr/lib/sinit/sinit; PID 1 is detected
# via getpid()==1. The client tools dispatch on their basename.
define SINIT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/sinit $(TARGET_DIR)/usr/lib/sinit/sinit
	mkdir -p $(TARGET_DIR)/sbin $(TARGET_DIR)/usr/bin
	ln -sf /usr/lib/sinit/sinit $(TARGET_DIR)/sbin/init
	ln -sf /usr/lib/sinit/sinit $(TARGET_DIR)/usr/bin/atomctl
	ln -sf /usr/lib/sinit/sinit $(TARGET_DIR)/usr/bin/systemctl
	ln -sf /usr/lib/sinit/sinit $(TARGET_DIR)/usr/bin/reboot
	ln -sf /usr/lib/sinit/sinit $(TARGET_DIR)/usr/bin/poweroff
	ln -sf /usr/lib/sinit/sinit $(TARGET_DIR)/usr/bin/halt
	# Base target skeleton systemd used to provide; sinit reads these and walks
	# the Requires/After chain (graphical->multi-user->basic->sysinit) plus each
	# target's .wants/ set. Vendor units live in /usr/lib/systemd/system.
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system
	cp -a $(SINIT_PKGDIR)/system/*.target $(TARGET_DIR)/usr/lib/systemd/system/
endef

$(eval $(generic-package))
