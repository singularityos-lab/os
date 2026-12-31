#!/bin/bash
# build-loader.sh ROOT_PUB OUTPUT: builds the UEFI loader of the AtomLoops checkout for
# $ARCH, with the trust root in ROOT_PUB.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
key=$(realpath "$1")
output=$(realpath -m "$2")
. "$here/foundation-host.sh"
tool=$(bash "$here/atomloops-tool.sh" atom-build)
cd "$ATOMLOOPS"
"$tool" loader "$ARCH" "$key" >&2
cp "out/$LOADER_NAME" "$output"
