#!/bin/sh

# Build Bolthole, select the archived VeraCrypt package for this operating
# system, verify the recovery kit, and install both packages in one APT
# transaction. VeraCrypt is never downloaded, although APT may obtain ordinary
# OS dependencies from configured repositories if they are not already present.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
VERSION=$(cat "$ROOT/VERSION")
RELEASE="$ROOT/vendor/veracrypt/1.26.29"

[ "$(id -u)" -eq 0 ] || {
    echo "Run this installer as root: sudo ./install.sh" >&2
    exit 1
}
[ -r /etc/os-release ] || { echo "Cannot identify this operating system." >&2; exit 1; }
. /etc/os-release
architecture=$(dpkg --print-architecture)

vendor=$("$ROOT/scripts/select-vendor.sh" \
    "${ID:-unknown}" "${VERSION_ID:-unknown}" "$architecture") || {
        echo "See docs/RECOVERY_KIT.md for the supported matrix." >&2
        exit 1
    }

"$ROOT/scripts/verify-vendor.sh"
"$ROOT/scripts/build-package.sh"

apt-get install --yes "$RELEASE/packages/$vendor" "$ROOT/dist/bolthole_${VERSION}_all.deb"
echo "Bolthole and the archived VeraCrypt release are installed."
echo "Run: bolthole check"
