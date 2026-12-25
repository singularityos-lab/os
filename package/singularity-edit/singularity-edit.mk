################################################################################
#
# singularity-edit
#
################################################################################

SINGULARITY_EDIT_VERSION = 5b3fd46df99729e486cc45655ecf1d74910885e1
SINGULARITY_EDIT_SITE = $(call github,singularityos-lab,singularity-edit,$(SINGULARITY_EDIT_VERSION))
SINGULARITY_EDIT_LICENSE = GPL-3.0+
SINGULARITY_EDIT_LICENSE_FILES = LICENSE
SINGULARITY_EDIT_INSTALL_STAGING = YES
SINGULARITY_EDIT_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit gtksourceview libsecret fotone vt-sit

SINGULARITY_EDIT_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_EDIT_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-edit,singularity-edit)
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-edit-mcp,singularity-edit-mcp)
endef
SINGULARITY_EDIT_PRE_CONFIGURE_HOOKS += SINGULARITY_EDIT_BUILD_FOUNDATION

SINGULARITY_EDIT_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-edit \
	-Dfoundation_mcp_binary=$(@D)/build-foundation/singularity-edit-mcp

$(eval $(meson-package))
