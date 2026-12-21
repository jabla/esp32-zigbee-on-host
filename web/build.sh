#!/bin/sh
# Builds the web flasher into OUT: the page, ESP Web Tools, the images and one manifest per board.
# Usage: web/build.sh FIRMWARE-DIR VERSION OUT
#   FIRMWARE-DIR: ot-rcp-<board>.factory.bin of all boards (firmware/build.sh or a release)
set -eu

here=$(cd "$(dirname "$0")" && pwd)
firmware=$1
version=$2
out=$3

npm ci --prefix "$here" --ignore-scripts --no-audit --no-fund

mkdir "$out"
cp "$here/index.html" "$out/"
cp -R "$here/node_modules/esp-web-tools/dist/web" "$out/esp-web-tools"
cp "$here/node_modules/esp-web-tools/LICENSE" "$out/esp-web-tools/"

# manifest BOARD CHIP NAME
manifest() {
    cp "$firmware/ot-rcp-$1.factory.bin" "$out/"
    cat > "$out/$1.json" <<JSON
{
  "name": "$3",
  "version": "$version",
  "new_install_improv_wait_time": 0,
  "builds": [{ "chipFamily": "$2", "parts": [{ "path": "ot-rcp-$1.factory.bin", "offset": 0 }] }]
}
JSON
}

manifest esp32c6 ESP32-C6 "Zigbee radio (ESP32-C6)"
manifest xiao-esp32c6 ESP32-C6 "Zigbee radio (XIAO ESP32-C6, onboard antenna)"
manifest xiao-esp32c6-ext ESP32-C6 "Zigbee radio (XIAO ESP32-C6, external antenna)"
manifest esp32h2 ESP32-H2 "Zigbee radio (ESP32-H2)"
