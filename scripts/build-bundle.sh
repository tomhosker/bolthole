#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BOLTHOLE_VERSION=$(cat "$ROOT/VERSION")
VENDOR_PACKAGE=${1:-}
TARGET=${2:-}
OUTPUT=${3:-"$ROOT/dist"}
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-1784934000}
export SOURCE_DATE_EPOCH
WORK=$(mktemp -d "${TMPDIR:-/tmp}/bolthole-bundle.XXXXXX")
trap 'rm -rf -- "$WORK"' EXIT HUP INT TERM

[ -f "$VENDOR_PACKAGE" ] || {
    echo "Usage: build-bundle.sh VENDOR_PACKAGE TARGET [OUTPUT]" >&2
    exit 2
}
case "$TARGET" in
    ''|*[!0-9A-Za-z._-]*) echo "Invalid release target: $TARGET" >&2; exit 2 ;;
esac

VERACRYPT_VERSION=$(dpkg-deb -f "$VENDOR_PACKAGE" Version)
VERACRYPT_DEPENDS=$(dpkg-deb -f "$VENDOR_PACKAGE" Depends)
ARCHITECTURE=$(dpkg-deb -f "$VENDOR_PACKAGE" Architecture)
BUNDLE_VERSION="${BOLTHOLE_VERSION}+veracrypt1.26.29"

dpkg-deb --raw-extract "$VENDOR_PACKAGE" "$WORK"
rm -f "$WORK/DEBIAN/control" "$WORK/DEBIAN/md5sums"

sed \
    -e "s|@BUNDLE_VERSION@|$BUNDLE_VERSION|g" \
    -e "s|@ARCHITECTURE@|$ARCHITECTURE|g" \
    -e "s|@VERACRYPT_DEPENDS@|$VERACRYPT_DEPENDS|g" \
    -e "s|@VERACRYPT_VERSION@|$VERACRYPT_VERSION|g" \
    "$ROOT/packaging/bundle-control.in" > "$WORK/DEBIAN/control"

mkdir -p "$WORK/usr/share/doc/bolthole" "$OUTPUT"
install -m 0755 "$ROOT/bin/bolthole" "$WORK/usr/bin/bolthole"
install -m 0644 "$ROOT/README.md" "$WORK/usr/share/doc/bolthole/README.md"
install -m 0644 "$ROOT/docs/SETUP.md" "$WORK/usr/share/doc/bolthole/SETUP.md"
install -m 0644 "$ROOT/docs/RECOVERY_KIT.md" "$WORK/usr/share/doc/bolthole/RECOVERY_KIT.md"
install -m 0644 \
    "$ROOT/vendor/veracrypt/1.26.29/trust/License.txt" \
    "$WORK/usr/share/doc/bolthole/VeraCrypt-License.txt"

find "$WORK" -type d -exec chmod 0755 {} +
find "$WORK" -print0 | xargs -0 touch --date="@$SOURCE_DATE_EPOCH"

PACKAGE="$OUTPUT/bolthole_${BOLTHOLE_VERSION}_${TARGET}.deb"
dpkg-deb --root-owner-group --build "$WORK" "$PACKAGE"
printf 'Built %s\n' "$PACKAGE"
