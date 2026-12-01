################################################################################
#
# sinty-matrix
#
################################################################################

SINTY_MATRIX_VERSION = 09cf09370d6577c16ea04ba43a861eba9b742598
SINTY_MATRIX_SITE = $(call github,singularityos-lab,sinty-matrix,$(SINTY_MATRIX_VERSION))
SINTY_MATRIX_LICENSE = GPL-3.0-only
SINTY_MATRIX_LICENSE_FILES = LICENSE
SINTY_MATRIX_DEPENDENCIES = host-foundation host-clang host-llvm host-lld
SINTY_MATRIX_CFLAGS = $(TARGET_CFLAGS) $(if $(BR2_x86_64),-march=x86-64-v2)

define SINTY_MATRIX_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -C $(@D) BUILD_DIR=$(@D)/out \
		FOUNDATION=$(HOST_FOUNDATION_SDK)/bin/foundationc \
		FOUNDATION_SELFHOST=$(HOST_FOUNDATION_SDK)/bin/foundationc-selfhost \
		CLANG=$(HOST_DIR)/bin/clang.br_real OBJCOPY=$(HOST_DIR)/bin/llvm-objcopy \
		CC="$(TARGET_CC)" AR="$(TARGET_AR)" \
		CFLAGS="$(SINTY_MATRIX_CFLAGS)" LDFLAGS="$(TARGET_LDFLAGS) -s"
endef

define SINTY_MATRIX_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/out/sinty-matrixd $(TARGET_DIR)/usr/libexec/sinty-matrixd
	$(INSTALL) -D -m 0755 $(@D)/out/sinty-matrixctl $(TARGET_DIR)/usr/bin/sinty-matrixctl
	$(INSTALL) -D -m 0644 $(@D)/out/uno-q.bin $(TARGET_DIR)/usr/share/sinty-matrix/uno-q.bin
	$(INSTALL) -D -m 0644 $(@D)/data/devices/arduino,imola.conf $(TARGET_DIR)/usr/share/sinty-matrix/devices/arduino,imola.conf
	$(INSTALL) -D -m 0644 $(@D)/data/sinty-matrixd.service $(TARGET_DIR)/usr/lib/systemd/system/sinty-matrixd.service
	mkdir -p $(TARGET_DIR)/usr/lib/systemd/system/graphical.target.wants
	ln -sf /usr/lib/systemd/system/sinty-matrixd.service $(TARGET_DIR)/usr/lib/systemd/system/graphical.target.wants/sinty-matrixd.service
endef

$(eval $(generic-package))
