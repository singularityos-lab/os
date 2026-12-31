#!/bin/bash
# atomloops-tool.sh NAME: prints the path of a program of the AtomLoops checkout for
# the build machine, and builds it the first time.
set -euo pipefail
name=$1
root=$(cd "${ATOMLOOPS:?set ATOMLOOPS to an AtomLoops checkout}" && pwd)
ATOMLOOPS=$root
. "$(dirname "$0")/foundation-host.sh"
out="$root/out/$name"
if [ ! -x "$out" ]; then
    mkdir -p "$root/out"
    (
        cd "$root/$name"
        foundation package prepare . --compiler "$(command -v foundationc)"
        FOUNDATION_C_COMPILER=cc foundationc build . --backend forge -o "$out"
    ) >&2
fi
printf '%s\n' "$out"
