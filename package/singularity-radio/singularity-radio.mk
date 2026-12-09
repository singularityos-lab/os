################################################################################
#
# singularity-radio
#
################################################################################

SINGULARITY_RADIO_VERSION = 2f065c5035d24c79a1fe4b062c07dd47af5a4874
SINGULARITY_RADIO_SITE = $(call github,singularityos-lab,singularity-radio,$(SINGULARITY_RADIO_VERSION))
SINGULARITY_RADIO_LICENSE = GPL-3.0+
SINGULARITY_RADIO_LICENSE_FILES = LICENSE
SINGULARITY_RADIO_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee gstreamer1 gst1-plugins-base json-glib libsoup3

SINGULARITY_RADIO_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_RADIO_DEPENDENCIES += host-iride
SINGULARITY_RADIO_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
