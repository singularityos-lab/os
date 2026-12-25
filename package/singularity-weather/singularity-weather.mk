################################################################################
#
# singularity-weather
#
################################################################################

SINGULARITY_WEATHER_VERSION = 1efd047e8d7820371a345f8ab634651fcce99da4
SINGULARITY_WEATHER_SITE = $(call github,singularityos-lab,singularity-weather,$(SINGULARITY_WEATHER_VERSION))
SINGULARITY_WEATHER_LICENSE = GPL-3.0+
SINGULARITY_WEATHER_LICENSE_FILES = LICENSE
SINGULARITY_WEATHER_DEPENDENCIES = host-pkgconf host-gettext host-iride \
	singularity-toolkit

SINGULARITY_WEATHER_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

define SINGULARITY_WEATHER_BUILD_FOUNDATION
	$(call SINGULARITY_TOOLKIT_PROGRAM,singularity-weather,singularity-weather)
	$(call SINGULARITY_TOOLKIT_PROGRAM,widget,libsingularity-weather-widget.so)
endef
SINGULARITY_WEATHER_PRE_CONFIGURE_HOOKS += SINGULARITY_WEATHER_BUILD_FOUNDATION

SINGULARITY_WEATHER_CONF_OPTS = -Diride=enabled \
	-Dfoundation_binary=$(@D)/build-foundation/singularity-weather \
	-Dfoundation_widget=$(@D)/build-foundation/libsingularity-weather-widget.so

$(eval $(meson-package))
