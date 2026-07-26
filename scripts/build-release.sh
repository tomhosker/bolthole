#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BOLTHOLE_VERSION=$(cat "$ROOT/VERSION")

"$ROOT/scripts/verify-vendor.sh"
"$ROOT/scripts/build-package.sh"

printf '\nBuilt and verified dist/bolthole_%s_all.deb.\n' "$BOLTHOLE_VERSION"

if [ -r /etc/os-release ] && command -v dpkg >/dev/null 2>&1; then
    . /etc/os-release
    architecture=$(dpkg --print-architecture)
    if vendor=$("$ROOT/scripts/select-vendor.sh" \
        "${ID:-unknown}" "${VERSION_ID:-unknown}" "$architecture" 2>/dev/null); then
        printf 'To install the local packages explicitly, run:\n\n'
        printf '  sudo apt install ./%s ./%s\n' \
            "vendor/veracrypt/1.26.29/packages/$vendor" \
            "dist/bolthole_${BOLTHOLE_VERSION}_all.deb"
        exit 0
    fi
fi

printf '%s\n' \
    'This build host is not in the supported installation matrix.' \
    'See docs/RECOVERY_KIT.md for the appropriate local VeraCrypt package.'
