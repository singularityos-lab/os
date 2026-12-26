#!/bin/bash

set -e

REPO_DIR="$(pwd)"
. "${REPO_DIR}/scripts/arch.sh"

JOBS=$(nproc)
MEM_JOBS=$(awk '/^MemTotal:/ { print int($2 / 2621440) }' /proc/meminfo)
[ "${MEM_JOBS}" -ge 1 ] || MEM_JOBS=1
[ "${MEM_JOBS}" -lt "${JOBS}" ] && JOBS=${MEM_JOBS}
echo "compile: ${JOBS} jobs"

# Building an application takes one core and up to 5 GB, the shell 10 GB.
WORKERS=$(awk '/^MemTotal:/ { print int(($2 / 1048576 - 6) / 6) }' /proc/meminfo)
[ "${WORKERS}" -ge 1 ] || WORKERS=1

build() {
    env -u BUILD_DIR make -C buildroot-src \
        O="${REPO_DIR}/${BUILD_DIR}" \
        BR2_EXTERNAL="${REPO_DIR}" \
        BR2_DL_DIR="${REPO_DIR}/buildroot-dl" \
        -j${JOBS} "$@"
}

# The enabled applications that link the shared toolkit, the longest one first.
applications() {
    local recipe name
    for recipe in package/singularity-shell/singularity-shell.mk $(grep -l SINGULARITY_TOOLKIT_PROGRAM package/*/*.mk); do
        name=$(basename "${recipe}" .mk)
        [ "${name}" != singularity-toolkit ] || continue
        if grep -qx "BR2_PACKAGE_$(tr 'a-z-' 'A-Z_' <<<"${name}")=y" "${BUILD_DIR}/.config"; then
            echo "${name}"
        fi
    done | awk '!seen[$0]++'
}

# Builds the applications side by side, once everything they need is installed.
# The last build installs them, and builds again the ones that failed here.
build_applications() {
    local name names log
    names=$(applications)
    [ -n "${names}" ] || return 0
    build $(printf '%s-depends ' ${names})
    for name in ${names}; do
        while [ "$(jobs -rp | wc -l)" -ge "${WORKERS}" ]; do sleep 1; done
        log="${BUILD_DIR}/build/.${name}.log"
        {
            if build "${name}-build" > "${log}" 2>&1; then
                echo "compile: ${name} is built"
            else
                echo "compile: ${name} did not build next to the others, see below"
                tail -n 5 "${log}" | sed 's/error/problem/g'
            fi
            rm -f "${log}"
        } &
        # Every make writes the list of external recipes while it starts.
        sleep 8
    done
    wait
}

# An application names the toolkit by the digest of its interface: the ones
# linked to another toolkit than this one are built again.
if grep -qx BR2_PACKAGE_SINGULARITY_TOOLKIT=y "${BUILD_DIR}/.config"; then
    build singularity-toolkit
    python3 scripts/drop-stale-applications.py "${BUILD_DIR}"
    [ "${WORKERS}" -eq 1 ] || build_applications
fi

build
