################################################################################
#
# singularity-weather
#
################################################################################

SINGULARITY_WEATHER_VERSION = 15a0c5f47cf0e374e0b314901acdf595d445ef29
SINGULARITY_WEATHER_SITE = $(call github,singularityos-lab,singularity-weather,$(SINGULARITY_WEATHER_VERSION))
SINGULARITY_WEATHER_LICENSE = GPL-3.0+
SINGULARITY_WEATHER_LICENSE_FILES = LICENSE
SINGULARITY_WEATHER_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib libsoup3

SINGULARITY_WEATHER_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_WEATHER_DEPENDENCIES += host-iride
SINGULARITY_WEATHER_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
