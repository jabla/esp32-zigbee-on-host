#!/bin/sh
# Builds the patched zigbee-on-host: the commit pinned in UPSTREAM plus patches/*.patch.
# Output: zoh/dist. Needs git, node >= 22.12 and npm.
# --check: run the upstream CI checks after each patch (Biome, tsc, build:prod, tests with coverage).
set -eu

here=$(cd "$(dirname "$0")" && pwd)
repo=$(sed -n 's/^repo: *//p' "$here/UPSTREAM")
commit=$(sed -n 's/^commit: *\([0-9a-f]*\).*/\1/p' "$here/UPSTREAM")
src="$here/build/zigbee-on-host"

rm -rf "$here/build"
git init -q "$src"
git -C "$src" fetch -q --depth 1 "$repo" "$commit"
git -C "$src" -c advice.detachedHead=false checkout -q FETCH_HEAD
cd "$src"
npm ci --no-audit --no-fund

for patch in "$here"/patches/*.patch; do
    echo "== $(basename "$patch")"
    git apply "$patch"

    if [ "${1:-}" = "--check" ]; then
        npm run check:ci
        npx tsc --noEmit
        npm run build:prod
        npm run test:cov
    fi
done

# same build as the npm package, tsc emits nothing while its build info exists
rm -rf dist ./*.tsbuildinfo
npm run build:prod
find dist -name '*.tsbuildinfo' -delete
rm -rf "$here/dist"
mv dist "$here/dist"
echo "dist: $here/dist"
