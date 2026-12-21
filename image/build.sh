#!/bin/sh
# Builds the app image locally from zoh/dist (zoh/build.sh).
# Usage: image/build.sh amd64|aarch64 [TAG]
set -eu

here=$(cd "$(dirname "$0")" && pwd)
. "$here/bases.env"

case "${1:-}" in
    amd64) base=$APP_IMAGE_amd64 platform=linux/amd64 ;;
    aarch64) base=$APP_IMAGE_aarch64 platform=linux/arm64 ;;
    *) echo "usage: $0 amd64|aarch64 [TAG]" >&2; exit 2 ;;
esac

${CONTAINER_ENGINE:-podman} build --platform "$platform" \
    --build-arg "BASE=$base" --build-arg "ZOH=$ZOH" \
    --build-context "dist=$here/../zoh/dist" \
    -t "localhost/esp32-zigbee-on-host-app-$1:${2:-dev}" "$here"
