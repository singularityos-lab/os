################################################################################
#
# singularity-toolkit
#
################################################################################

# Shared by every Foundation application. The soname of each library carries
# the digest of its interface, so applications are built against this very tree.
SINGULARITY_TOOLKIT_VERSION = 62f35f3b170d9f6cdd033dc2b48d85f63fbe059e
SINGULARITY_TOOLKIT_SITE = $(call github,singularityos-lab,libsinty,$(SINGULARITY_TOOLKIT_VERSION))
SINGULARITY_TOOLKIT_SIT_VERSION = 75aa6104c474f71b45f25c63511487879d981d8b
# The office applications share a package of singularity-draw that uses sit.
SINGULARITY_TOOLKIT_DRAW_VERSION = df7515fe2a1423abf19ead79db584b8f909f4f75
SINGULARITY_TOOLKIT_EXTRA_DOWNLOADS = \
	$(call github,singularityos-lab,sit,$(SINGULARITY_TOOLKIT_SIT_VERSION))/sit-$(SINGULARITY_TOOLKIT_SIT_VERSION).tar.gz \
	$(call github,singularityos-lab,singularity-draw,$(SINGULARITY_TOOLKIT_DRAW_VERSION))/singularity-draw-$(SINGULARITY_TOOLKIT_DRAW_VERSION).tar.gz
SINGULARITY_TOOLKIT_LICENSE = GPL-3.0+
SINGULARITY_TOOLKIT_LICENSE_FILES = LICENSE
SINGULARITY_TOOLKIT_DEPENDENCIES = \
	host-foundation \
	host-foundation-build \
	host-gettext \
	host-python3 \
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
	mkdir -p $(SINGULARITY_TOOLKIT_TREE)/sources/libsinty \
		$(SINGULARITY_TOOLKIT_TREE)/sources/sit \
		$(SINGULARITY_TOOLKIT_TREE)/sources/singularity-draw
	$(TAR) xzf $(SINGULARITY_TOOLKIT_DL_DIR)/$(SINGULARITY_TOOLKIT_SOURCE) \
		--strip-components=1 -C $(SINGULARITY_TOOLKIT_TREE)/sources/libsinty
	$(TAR) xzf $(SINGULARITY_TOOLKIT_DL_DIR)/sit-$(SINGULARITY_TOOLKIT_SIT_VERSION).tar.gz \
		--strip-components=1 -C $(SINGULARITY_TOOLKIT_TREE)/sources/sit
	$(TAR) xzf $(SINGULARITY_TOOLKIT_DL_DIR)/singularity-draw-$(SINGULARITY_TOOLKIT_DRAW_VERSION).tar.gz \
		--strip-components=1 -C $(SINGULARITY_TOOLKIT_TREE)/sources/singularity-draw
	$(SINGULARITY_TOOLKIT_ENV) sh $(SINGULARITY_TOOLKIT_SCRIPTS)/build-libraries
endef

define SINGULARITY_TOOLKIT_INSTALL_TARGET_CMDS
	rm -rf $(TARGET_DIR)/usr/share/sit/icons
	mkdir -p $(TARGET_DIR)/usr/lib $(TARGET_DIR)/usr/share/sit/icons
	rm -f $(TARGET_DIR)/usr/lib/libfoundation-runtime.so.* \
		$(TARGET_DIR)/usr/lib/libsit.so.* $(TARGET_DIR)/usr/lib/libsit.gio.so.* \
		$(TARGET_DIR)/usr/lib/libsinty.so.* $(TARGET_DIR)/usr/lib/libsinty.*.so.*
	find $(SINGULARITY_TOOLKIT_TREE)/lib -type f -name '*.so.*' \
		-exec $(INSTALL) -m 0755 -t $(TARGET_DIR)/usr/lib {} +
	cp -r $(SINGULARITY_TOOLKIT_TREE)/sources/sit/foundation/sit/icons/. \
		$(TARGET_DIR)/usr/share/sit/icons/
	mkdir -p $(TARGET_DIR)/usr/share/singularity
	cp -r $(SINGULARITY_TOOLKIT_TREE)/sources/libsinty/data/. $(TARGET_DIR)/usr/share/singularity/
	test -f $(TARGET_DIR)/usr/share/sit/icons/switch-on-symbolic.svg
	set -e; for catalogue in libsinty/po:libsingularity sit/foundation/sit/po:sit1; do \
		for language in $(SINGULARITY_TOOLKIT_TREE)/sources/$${catalogue%%:*}/*.po; do \
			folder=$(TARGET_DIR)/usr/share/locale/$$(basename $$language .po)/LC_MESSAGES; \
			mkdir -p $$folder; \
			$(HOST_DIR)/bin/msgfmt -o $$folder/$${catalogue##*:}.mo $$language; \
		done; \
	done
endef

# Builds member $(1) of the application being built as program $(2), linked to
# the shared toolkit.
define SINGULARITY_TOOLKIT_PROGRAM
	$(SINGULARITY_TOOLKIT_ENV) sh $(SINGULARITY_TOOLKIT_SCRIPTS)/build-program \
		$(@D) $(1) $(@D)/build-foundation/$(2)
endef

$(eval $(generic-package))
