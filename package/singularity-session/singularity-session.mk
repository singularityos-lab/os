################################################################################
#
# singularity-session
#
################################################################################

SINGULARITY_SESSION_VERSION = 258b63600ce297a2a17fde4c771225b7a3856855
SINGULARITY_SESSION_SITE = $(call github,singularityos-lab,singularity-session,$(SINGULARITY_SESSION_VERSION))
SINGULARITY_SESSION_LICENSE = GPL-3.0+
SINGULARITY_SESSION_LICENSE_FILES = LICENSE
SINGULARITY_SESSION_DEPENDENCIES = host-pkgconf host-foundation host-foundation-build

SINGULARITY_SESSION_CONF_OPTS = -Dbinary=false

define SINGULARITY_SESSION_BUILD_PROGRAM
	cd $(@D) && $(FOUNDATION_TARGET_ENV) $(FOUNDATION_TARGET_BUILD) \
		-o $(@D)/foundation-out/singularity-session
endef
SINGULARITY_SESSION_POST_BUILD_HOOKS += SINGULARITY_SESSION_BUILD_PROGRAM

define SINGULARITY_SESSION_INSTALL_PROGRAM
	$(INSTALL) -D -m 0755 $(@D)/foundation-out/singularity-session \
		$(TARGET_DIR)/usr/bin/singularity-session
endef
SINGULARITY_SESSION_POST_INSTALL_TARGET_HOOKS += SINGULARITY_SESSION_INSTALL_PROGRAM

$(eval $(meson-package))
