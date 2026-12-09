################################################################################
#
# singularity-themes
#
################################################################################

SINGULARITY_THEMES_VERSION = e501f79677e21c18304cba314fe5bfcc535d6709
SINGULARITY_THEMES_SITE = $(call github,singularityos-lab,singularity-themes,$(SINGULARITY_THEMES_VERSION))
SINGULARITY_THEMES_LICENSE = GPL-3.0+
SINGULARITY_THEMES_LICENSE_FILES = LICENSE
SINGULARITY_THEMES_DEPENDENCIES = host-pkgconf

SINGULARITY_THEMES_DEPENDENCIES += host-iride
SINGULARITY_THEMES_CONF_OPTS += -Diride=enabled

SINGULARITY_THEMES_DEPENDENCIES += host-sit
SINGULARITY_THEMES_CONF_OPTS += -Dprerender=enabled

$(eval $(meson-package))
