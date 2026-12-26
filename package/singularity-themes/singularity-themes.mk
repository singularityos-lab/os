################################################################################
#
# singularity-themes
#
################################################################################

SINGULARITY_THEMES_VERSION = 9aaf93b43f0688a474a4f866aeffa1a654da1f11
SINGULARITY_THEMES_SITE = $(call github,singularityos-lab,singularity-themes,$(SINGULARITY_THEMES_VERSION))
SINGULARITY_THEMES_LICENSE = GPL-3.0+
SINGULARITY_THEMES_LICENSE_FILES = LICENSE
SINGULARITY_THEMES_DEPENDENCIES = host-pkgconf

SINGULARITY_THEMES_DEPENDENCIES += host-iride
SINGULARITY_THEMES_CONF_OPTS += -Diride=enabled

SINGULARITY_THEMES_DEPENDENCIES += host-sit
SINGULARITY_THEMES_CONF_OPTS += -Dprerender=enabled

$(eval $(meson-package))
