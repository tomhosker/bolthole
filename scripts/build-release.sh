#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BOLTHOLE_VERSION=$(cat "$ROOT/VERSION")
PACKAGES="$ROOT/vendor/veracrypt/1.26.29/packages"

"$ROOT/scripts/verify-vendor.sh"
"$ROOT/scripts/build-bundle.sh" \
    "$PACKAGES/veracrypt-console-1.26.29-Ubuntu-24.04-amd64.deb" \
    ubuntu24.04_amd64
"$ROOT/scripts/build-bundle.sh" \
    "$PACKAGES/veracrypt-console-1.26.29-Ubuntu-24.04-arm64.deb" \
    ubuntu24.04_arm64
"$ROOT/scripts/build-bundle.sh" \
    "$PACKAGES/veracrypt-console-1.26.29-Debian-13-arm64.deb" \
    debian13_arm64

printf '\nBuilt and verified release files:\n'
printf '  dist/bolthole_%s_ubuntu24.04_amd64.deb\n' "$BOLTHOLE_VERSION"
printf '  dist/bolthole_%s_ubuntu24.04_arm64.deb\n' "$BOLTHOLE_VERSION"
printf '  dist/bolthole_%s_debian13_arm64.deb\n' "$BOLTHOLE_VERSION"
