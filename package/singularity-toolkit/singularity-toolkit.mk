################################################################################
#
# singularity-toolkit
#
################################################################################

# Shared by every Foundation application. The soname of each library carries
# the digest of its interface, so applications are built against this very tree.
SINGULARITY_TOOLKIT_VERSION = 1928417b25382a9ebb8054a995adea01b92c6e73
SINGULARITY_TOOLKIT_SITE = $(call github,singularityos-lab,libsinty,$(SINGULARITY_TOOLKIT_VERSION))
SINGULARITY_TOOLKIT_SIT_VERSION = 102a5b4d21697eadcd8669b9cf027248822dc57b
SINGULARITY_TOOLKIT_EXTRA_DOWNLOADS = \
	$(call github,singularityos-lab,sit,$(SINGULARITY_TOOLKIT_SIT_VERSION))/sit-$(SINGULARITY_TOOLKIT_SIT_VERSION).tar.gz
SINGULARITY_TOOLKIT_LICENSE = GPL-3.0+
SINGULARITY_TOOLKIT_LICENSE_FILES = LICENSE
SINGULARITY_TOOLKIT_DEPENDENCIES = \
	host-foundation \
	host-foundation-build \
	fontconfig \
	freetype \
	harfbuzz \
	iride \
	jpeg \
	libglib2 \
	libpng \
	libxkbcommon \
	openssl \
	vulkan-loader \
	wayland \
	webp \
	zlib

SINGULARITY_TOOLKIT_TREE = $(BUILD_DIR)/.singularity-toolkit
SINGULARITY_TOOLKIT_SCRIPTS = $(BR2_EXTERNAL_SINGULARITY_PATH)/package/singularity-toolkit
SINGULARITY_TOOLKIT_ENV = \
	$(FOUNDATION_TARGET_ENV) \
	FOUNDATION_SDK_ROOT=$(or $(FOUNDATION_VERIFY_SDK),$(HOST_FOUNDATION_SDK)) \
	TOOLKIT_TREE=$(SINGULARITY_TOOLKIT_TREE)

define SINGULARITY_TOOLKIT_BUILD_CMDS
	rm -rf $(SINGULARITY_TOOLKIT_TREE)
	mkdir -p $(SINGULARITY_TOOLKIT_TREE)/libsinty-own/repo \
		$(SINGULARITY_TOOLKIT_TREE)/libsinty-own/sit
	$(TAR) xzf $(SINGULARITY_TOOLKIT_DL_DIR)/$(SINGULARITY_TOOLKIT_SOURCE) \
		--strip-components=1 -C $(SINGULARITY_TOOLKIT_TREE)/libsinty-own/repo
	$(TAR) xzf $(SINGULARITY_TOOLKIT_DL_DIR)/sit-$(SINGULARITY_TOOLKIT_SIT_VERSION).tar.gz \
		--strip-components=1 -C $(SINGULARITY_TOOLKIT_TREE)/libsinty-own/sit
	$(SINGULARITY_TOOLKIT_ENV) sh $(SINGULARITY_TOOLKIT_SCRIPTS)/build-libraries
endef

define SINGULARITY_TOOLKIT_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/share/sit/icons
	mkdir -p $(TARGET_DIR)/usr/lib $(TARGET_DIR)/usr/share/sit/icons
	rm -f $(TARGET_DIR)/usr/lib/libfoundation-runtime.so.* \
		$(TARGET_DIR)/usr/lib/libsit.so.* $(TARGET_DIR)/usr/lib/libsit.gio.so.* \
		$(TARGET_DIR)/usr/lib/libsinty.so.* $(TARGET_DIR)/usr/lib/libsinty.i18n.so.*
	find $(SINGULARITY_TOOLKIT_TREE)/lib -type f -name '*.so.*' \
		-exec $(INSTALL) -m 0755 -t $(TARGET_DIR)/usr/lib {} +
	cp -r $(SINGULARITY_TOOLKIT_TREE)/libsinty-own/sit/foundation/sit/icons/. \
		$(TARGET_DIR)/usr/share/sit/icons/
	test -f $(TARGET_DIR)/usr/share/sit/icons/switch-on-symbolic.svg
endef

# Builds member $(1) of the application being built as program $(2), linked to
# the shared toolkit.
define SINGULARITY_TOOLKIT_PROGRAM
	$(SINGULARITY_TOOLKIT_ENV) sh $(SINGULARITY_TOOLKIT_SCRIPTS)/build-program \
		$(@D) $(1) $(@D)/build-foundation/$(2)
endef

$(eval $(generic-package))
