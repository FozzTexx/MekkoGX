#!/bin/sh
# Make sure MekkoGX can build software which doesn't use FujiNet.
#
# Builds a program with FUJINET_LIB undefined and fails if a platform:
#   - doesn't build
#   - uses a FujiNet file, such as a linker config, in a build command
#   - puts "FUJI" into something it built
#
# Usage: tests/no-fujinet/check.sh [platform ...]
# Checks everything in mekkogx/platforms if no platform is given.

cd "$(dirname "$0")/../.." || exit 1

CONFIG=tests/no-fujinet/Makefile
OUT=build/no-fujinet

# Don't let the caller's settings turn FujiNet back on
unset FUJINET_LIB MAKEFLAGS MAKEOVERRIDES

if [ $# -eq 0 ]; then
    for mk in mekkogx/platforms/*.mk; do
        set -- "$@" "$(basename "${mk}" .mk)"
    done
fi

rm -rf "${OUT}"
mkdir -p "${OUT}"

failed=""
for platform in "$@"; do
    log="${OUT}/${platform}.log"
    r2r="${OUT}/r2r/${platform}"
    why=""

    if ! make -f "${CONFIG}" MEKKO_CONFIG="${CONFIG}" \
        BUILD_DIR="${OUT}/obj" R2R_DIR="${OUT}/r2r" CACHE_DIR="${OUT}/cache" \
        "${platform}/r2r" > "${log}" 2>&1; then
        why="does not build without FUJINET_LIB"
    elif [ -z "$(ls -A "${r2r}" 2>/dev/null)" ]; then
        why="built nothing"
    else
        # Ignore our own directory name and the FUJINET_LIB messages
        used=$(sed -e 's|no-fujinet||g' -e '/^FUJINET_LIB not defined$/d' "${log}" \
            | grep -iE '(^|[^[:alnum:]])[[:alnum:]_./-]*fujinet[[:alnum:]_-]*\.(cfg|py|lib|s|o|inc|h)' | head -3)
        stamped=$(LC_ALL=C grep -rlaF FUJI "${r2r}")
        if [ -n "${used}" ]; then
            why="uses a FujiNet file without FUJINET_LIB"
            echo "${used}"
        elif [ -n "${stamped}" ]; then
            why="puts \"FUJI\" in its output without FUJINET_LIB"
            echo "${stamped}"
        fi
    fi

    if [ -z "${why}" ]; then
        echo "ok    ${platform}"
    else
        echo "FAIL  ${platform}: ${why}"
        [ -s "${log}" ] && tail -15 "${log}" | sed 's/^/        /'
        failed="${failed} ${platform}"
    fi
done

if [ -n "${failed}" ]; then
    echo
    echo "Failed:${failed}"
    echo "FujiNet-specific steps must only happen when FUJINET_LIB is defined."
    exit 1
fi
