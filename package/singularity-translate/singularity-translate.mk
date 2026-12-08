################################################################################
#
# singularity-translate
#
################################################################################

SINGULARITY_TRANSLATE_VERSION = 7fba656280e98ba5a23e1392e5b3e69351cb6afc
SINGULARITY_TRANSLATE_SITE = $(call github,singularityos-lab,singularity-translate,$(SINGULARITY_TRANSLATE_VERSION))
SINGULARITY_TRANSLATE_LICENSE = GPL-3.0+
SINGULARITY_TRANSLATE_LICENSE_FILES = LICENSE
SINGULARITY_TRANSLATE_INSTALL_STAGING = YES
SINGULARITY_TRANSLATE_DEPENDENCIES = host-pkgconf host-vala host-vetro host-gettext libsingularity sit libgee json-glib libpeas2 libsecret libsoup3

SINGULARITY_TRANSLATE_NINJA_ENV = XDG_DATA_HOME=$(STAGING_DIR)/usr/share

SINGULARITY_TRANSLATE_DEPENDENCIES += host-iride
SINGULARITY_TRANSLATE_CONF_OPTS += -Diride=enabled

$(eval $(meson-package))
