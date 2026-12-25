################################################################################
#
# singularity-themes
#
################################################################################

SINGULARITY_THEMES_VERSION = 4635c44da7fdedaee15f895bb328e8d1fd3e263e
SINGULARITY_THEMES_SITE = $(call github,singularityos-lab,singularity-themes,$(SINGULARITY_THEMES_VERSION))
SINGULARITY_THEMES_LICENSE = GPL-3.0+
SINGULARITY_THEMES_LICENSE_FILES = LICENSE
SINGULARITY_THEMES_DEPENDENCIES = host-pkgconf

SINGULARITY_THEMES_DEPENDENCIES += host-iride
SINGULARITY_THEMES_CONF_OPTS += -Diride=enabled

SINGULARITY_THEMES_DEPENDENCIES += host-sit
SINGULARITY_THEMES_CONF_OPTS += -Dprerender=enabled

$(eval $(meson-package))
