################################################################################
#
# singularity-translate
#
################################################################################

SINGULARITY_TRANSLATE_VERSION = 5278e637115ca51466d7bb8cc3d7a3b2e642229c
SINGULARITY_TRANSLATE_SITE = $(call github,singularityos-lab,singularity-translate,$(SINGULARITY_TRANSLATE_VERSION))
SINGULARITY_TRANSLATE_LICENSE = GPL-3.0+
SINGULARITY_TRANSLATE_LICENSE_FILES = LICENSE
SINGULARITY_TRANSLATE_INSTALL_STAGING = YES
SINGULARITY_TRANSLATE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib libpeas2 libsecret libsoup3

SINGULARITY_TRANSLATE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_TRANSLATE_DEPENDENCIES += host-iride
SINGULARITY_TRANSLATE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
