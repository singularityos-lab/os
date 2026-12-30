################################################################################
#
# singularity-tasks
#
################################################################################

SINGULARITY_TASKS_VERSION = 07ecee4a7692b276cddaca21535c4840b61e5cd3
SINGULARITY_TASKS_SITE = $(call github,singularityos-lab,singularity-tasks,$(SINGULARITY_TASKS_VERSION))
SINGULARITY_TASKS_LICENSE = GPL-3.0+
SINGULARITY_TASKS_LICENSE_FILES = LICENSE
SINGULARITY_TASKS_INSTALL_STAGING = YES
SINGULARITY_TASKS_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib libpeas2

SINGULARITY_TASKS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_TASKS_DEPENDENCIES += host-iride
SINGULARITY_TASKS_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
