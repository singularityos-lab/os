################################################################################
#
# singularity-translate
#
################################################################################

SINGULARITY_TRANSLATE_VERSION = 535c018e16bd7b8140d288dec9c2b8042ee584f3
SINGULARITY_TRANSLATE_SITE = $(call github,singularityos-lab,singularity-translate,$(SINGULARITY_TRANSLATE_VERSION))
SINGULARITY_TRANSLATE_LICENSE = GPL-3.0+
SINGULARITY_TRANSLATE_LICENSE_FILES = LICENSE
SINGULARITY_TRANSLATE_INSTALL_STAGING = YES
SINGULARITY_TRANSLATE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib libpeas2 libsecret libsoup3

SINGULARITY_TRANSLATE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_TRANSLATE_DEPENDENCIES += host-iride
SINGULARITY_TRANSLATE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
