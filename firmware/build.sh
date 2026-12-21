#!/usr/bin/env bash
# OpenThread RCP images for zigbee-on-host: ESP-IDF's examples/openthread/ot_rcp as it
# is, with Spinel over USB-Serial-JTAG.
#
#   firmware/build.sh get-idf DIR    fetch the pinned ESP-IDF into DIR and install its tools
#   firmware/build.sh [VARIANT...]   build the variants (default: all) into firmware/dist
#
# Building needs the ESP-IDF environment (. DIR/export.sh).
set -euo pipefail

IDF_REPO=https://github.com/espressif/esp-idf.git
IDF_BRANCH=release/v6.1
IDF_COMMIT=f055aa2808c74600d73215977dc53365f2b4010d
# History back to this date: git describe then names ESP-IDF the same way (IDF_VER)
IDF_SINCE=2026-04-01
# Python tools that shape the images (ESP-IDF's constraints allow ranges)
PY_PINS=(esptool==5.7.0 esp-idf-kconfig==3.15.0 idf-component-manager==3.1.3)

VARIANTS=(esp32c6 xiao-esp32c6 xiao-esp32c6-ext esp32h2)

HERE=$(cd "$(dirname "$0")" && pwd)
OUT=$HERE/dist
WORK=$HERE/build

die() {
    echo "build.sh: $*" >&2
    exit 1
}

get_idf() {
    local dir=$1
    git clone --branch "$IDF_BRANCH" --single-branch --shallow-since="$IDF_SINCE" "$IDF_REPO" "$dir"
    git -C "$dir" checkout --quiet --detach "$IDF_COMMIT"
    git -C "$dir" submodule update --init --recursive --depth 1
    "$dir/install.sh" esp32c6,esp32h2
    # shellcheck disable=SC1091
    . "$dir/export.sh" > /dev/null
    python -m pip install "${PY_PINS[@]}"
}

check_idf() {
    [ -n "${IDF_PATH:-}" ] || die "no ESP-IDF environment: run get-idf, then . DIR/export.sh"
    local head
    head=$(git -C "$IDF_PATH" rev-parse HEAD) || die "$IDF_PATH is not a git checkout"
    [ "$head" = "$IDF_COMMIT" ] || die "ESP-IDF is at $head, not at $IDF_COMMIT"
    [ -z "$(git -C "$IDF_PATH" status --porcelain --untracked-files=no)" ] || die "ESP-IDF has local changes"
}

build_variant() {
    local variant=$1 target board=
    case $variant in
        esp32c6) target=esp32c6 ;;
        xiao-esp32c6) target=esp32c6 board=XIAO_C6_RF_ANTENNA_ONBOARD ;;
        xiao-esp32c6-ext) target=esp32c6 board=XIAO_C6_RF_ANTENNA_EXTERNAL ;;
        esp32h2) target=esp32h2 ;;
        *) die "unknown variant $variant (known: ${VARIANTS[*]})" ;;
    esac

    local proj=$WORK/$variant
    rm -rf "$proj"
    mkdir -p "$WORK"
    cp -R "$IDF_PATH/examples/openthread/ot_rcp" "$proj"
    cp "$HERE/dependencies.lock" "$HERE/sdkconfig.defaults.rcp" "$proj/"
    local defaults="sdkconfig.defaults;sdkconfig.defaults.rcp"
    # The example's own version, also when the copy sits in a git checkout
    local args=(-D PROJECT_VER=1)
    if [ -n "$board" ]; then
        echo "CONFIG_$board=y" > "$proj/sdkconfig.defaults.board"
        defaults+=";sdkconfig.defaults.board"
        # COMPONENTS replaces the example's MINIMAL_BUILD list (main only)
        args+=(-D "EXTRA_COMPONENT_DIRS=$HERE/components" -D "COMPONENTS=main;xiao_c6_rf")
    fi
    local idf=(python "$IDF_PATH/tools/idf.py" -C "$proj" -B "$proj/build")
    "${idf[@]}" -D "SDKCONFIG_DEFAULTS=$defaults" "${args[@]}" set-target "$target"
    "${idf[@]}" build

    # One factory image for offset 0
    (cd "$proj/build" && python -m esptool --chip "$target" merge-bin -o "$OUT/ot-rcp-$variant.factory.bin" @flash_args)
}

if [ "${1:-}" = get-idf ]; then
    [ $# -eq 2 ] || die "usage: build.sh get-idf DIR"
    get_idf "$2"
    exit 0
fi

check_idf
# The only time stamp left in the images (OpenThread's version string): ESP-IDF's commit time
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git -C "$IDF_PATH" log -1 --format=%ct)}
export SOURCE_DATE_EPOCH

[ $# -gt 0 ] || set -- "${VARIANTS[@]}"
rm -rf "$OUT"
mkdir -p "$OUT"
for variant in "$@"; do
    build_variant "$variant"
done

(
    cd "$OUT"
    sha256sum -- *.factory.bin > SHA256SUMS
    {
        echo "ESP-IDF $IDF_COMMIT ($(git -C "$IDF_PATH" describe --always --tags --dirty --match 'v*.*'))"
        echo "SOURCE_DATE_EPOCH $SOURCE_DATE_EPOCH"
        riscv32-esp-elf-gcc --version | head -n1
        python -m pip list --format=freeze 2>/dev/null | grep -E '^(esptool|esp-idf-kconfig|idf-component-manager)=='
    } > build-info.txt
    cat build-info.txt SHA256SUMS
)
