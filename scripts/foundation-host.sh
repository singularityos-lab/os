# foundation-host.sh: puts the Foundation tools of the image build in PATH when the
# machine has none. Only these: the other host tools of the tree look for the
# libraries of the image. Clang is taken without the wrapper that aims it at the image.
if ! command -v foundationc >/dev/null; then
    repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
    tree="$repo/${BUILD_DIR:?}/host"
    tools="${ATOMLOOPS:?}/out/host-tools"
    [ -x "$tree/opt/foundation/bin/foundationc" ] || { echo "no foundationc in PATH nor in $tree" >&2; exit 1; }
    mkdir -p "$tools"
    ln -sf "$tree/bin/foundation" "$tree/bin/foundationc" "$tree/bin/lld-link" "$tools/"
    clang="$tree/bin/clang-21.br_real"
    [ -x "$clang" ] || clang="$tree/bin/clang-21"
    printf '#!/bin/sh\nexec %s "$@"\n' "$clang" > "$tools/clang"
    chmod 0755 "$tools/clang"
    export FOUNDATION_SDK_ROOT="$tree/opt/foundation"
    PATH="$tools:$PATH"
    export PATH
fi
