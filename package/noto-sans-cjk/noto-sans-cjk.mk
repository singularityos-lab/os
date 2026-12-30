################################################################################
#
# noto-sans-cjk
#
################################################################################

NOTO_SANS_CJK_VERSION = 2.004
NOTO_SANS_CJK_SITE = https://raw.githubusercontent.com/notofonts/noto-cjk
NOTO_SANS_CJK_SOURCE =
NOTO_SANS_CJK_EXTRA_DOWNLOADS = \
	Sans$(NOTO_SANS_CJK_VERSION)/Sans/OTC/NotoSansCJK-Regular.ttc \
	Sans$(NOTO_SANS_CJK_VERSION)/Sans/OTC/NotoSansCJK-Bold.ttc \
	Sans$(NOTO_SANS_CJK_VERSION)/LICENSE
NOTO_SANS_CJK_LICENSE = OFL-1.1
NOTO_SANS_CJK_LICENSE_FILES = LICENSE
NOTO_SANS_CJK_FONTS = NotoSansCJK-Regular.ttc NotoSansCJK-Bold.ttc

define NOTO_SANS_CJK_EXTRACT_CMDS
	cp $(addprefix $(NOTO_SANS_CJK_DL_DIR)/,$(NOTO_SANS_CJK_FONTS) LICENSE) $(@D)/
endef

define NOTO_SANS_CJK_INSTALL_TARGET_CMDS
	$(foreach f,$(NOTO_SANS_CJK_FONTS),\
		$(INSTALL) -D -m 0644 $(@D)/$(f) $(TARGET_DIR)/usr/share/fonts/noto-cjk/$(f)$(sep))
endef

$(eval $(generic-package))
