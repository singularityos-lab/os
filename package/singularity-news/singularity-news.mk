################################################################################
#
# singularity-news
#
################################################################################

SINGULARITY_NEWS_VERSION = 68cb1adddab2effa1add5a2d4aa108bc7a6ab905
SINGULARITY_NEWS_SITE = $(call github,singularityos-lab,singularity-news,$(SINGULARITY_NEWS_VERSION))
SINGULARITY_NEWS_LICENSE = GPL-3.0+
SINGULARITY_NEWS_LICENSE_FILES = LICENSE
SINGULARITY_NEWS_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib libsoup3 libxml2

SINGULARITY_NEWS_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_NEWS_DEPENDENCIES += host-iride
SINGULARITY_NEWS_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
