################################################################################
#
# singularity-session
#
################################################################################

SINGULARITY_SESSION_VERSION = 01123327173ae022084b43dc25daca87ad87ef77
SINGULARITY_SESSION_SITE = $(call github,singularityos-lab,singularity-session,$(SINGULARITY_SESSION_VERSION))
SINGULARITY_SESSION_LICENSE = GPL-3.0+
SINGULARITY_SESSION_LICENSE_FILES = LICENSE
SINGULARITY_SESSION_DEPENDENCIES = host-pkgconf

SINGULARITY_SESSION_CONF_OPTS = -Dlaunchers=false

$(eval $(meson-package))
