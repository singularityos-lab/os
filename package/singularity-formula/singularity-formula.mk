################################################################################
#
# singularity-formula
#
################################################################################

SINGULARITY_FORMULA_VERSION = 2fab30fdebdbbf55ce25a6c969d99f8aa9e39fbf
SINGULARITY_FORMULA_SITE = $(call github,singularityos-lab,singularity-formula,$(SINGULARITY_FORMULA_VERSION))
SINGULARITY_FORMULA_LICENSE = GPL-3.0+
SINGULARITY_FORMULA_LICENSE_FILES = LICENSE
SINGULARITY_FORMULA_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit cairo fontconfig freetype libgee harfbuzz libxml2 pango zlib

SINGULARITY_FORMULA_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_FORMULA_DEPENDENCIES += host-iride
SINGULARITY_FORMULA_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
