################################################################################
#
# vetro
#
################################################################################

VETRO_VERSION = c5c82873d905c2d1ed02f5e89c9c1a9b16f0d3f5
VETRO_SITE = $(call github,singularityos-lab,vetro,$(VETRO_VERSION))
VETRO_LICENSE = MIT
VETRO_LICENSE_FILES = LICENSE

HOST_VETRO_BUILD_TARGETS = .
HOST_VETRO_LDFLAGS = -X main.version=$(VETRO_VERSION)

# Upstream go.mod declares "module vetro" and the source imports
# vetro/internal/...; build against that module path instead of the
# URL-inferred github.com/singularityos-lab/vetro.
HOST_VETRO_GOMOD = vetro

$(eval $(host-golang-package))
