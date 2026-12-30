################################################################################
#
# singularity-polkit-agent
#
################################################################################

SINGULARITY_POLKIT_AGENT_VERSION = 45931d7ab86fdad364d58f463a7f3b5504187ecb
SINGULARITY_POLKIT_AGENT_SITE = $(call github,singularityos-lab,singularity-polkit-agent,$(SINGULARITY_POLKIT_AGENT_VERSION))
SINGULARITY_POLKIT_AGENT_LICENSE = GPL-3.0+
SINGULARITY_POLKIT_AGENT_LICENSE_FILES = LICENSE
SINGULARITY_POLKIT_AGENT_DEPENDENCIES = host-pkgconf host-gettext \
	singularity-toolkit polkit

SINGULARITY_POLKIT_AGENT_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_POLKIT_AGENT_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-polkit-agent,singularity-polkit-agent)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-polkit-auth-helper,singularity-polkit-auth-helper)
	$(call SINGULARITY_TOOLKIT_PROGRAM,cpak-ui-sinty,cpak-ui-sinty)
endef
SINGULARITY_POLKIT_AGENT_PRE_CONFIGURE_HOOKS += SINGULARITY_POLKIT_AGENT_BUILD_FOUNDATION

SINGULARITY_POLKIT_AGENT_CONF_OPTS = -Dfoundation_agent=$(@D)/build-foundation/singularity-polkit-agent \
	-Dfoundation_helper=$(@D)/build-foundation/singularity-polkit-auth-helper \
	-Dfoundation_cpak_ui=$(@D)/build-foundation/cpak-ui-sinty

define SINGULARITY_POLKIT_AGENT_BIN_SYMLINK
	ln -sf ../libexec/singularity-polkit-agent $(TARGET_DIR)/usr/bin/singularity-polkit-agent
endef
SINGULARITY_POLKIT_AGENT_POST_INSTALL_TARGET_HOOKS += SINGULARITY_POLKIT_AGENT_BIN_SYMLINK

$(eval $(meson-package))
