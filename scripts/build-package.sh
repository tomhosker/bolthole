#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BOLTHOLE_VERSION=$(cat "$ROOT/VERSION")
OUTPUT=${1:-"$ROOT/dist"}
SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-1784934000}
WORK=$(mktemp -d "${TMPDIR:-/tmp}/bolthole-package.XXXXXX")
trap 'rm -rf -- "$WORK"' EXIT HUP INT TERM

case "$BOLTHOLE_VERSION" in
    ''|*[!0-9A-Za-z.+:~-]*) echo "Invalid package version: $BOLTHOLE_VERSION" >&2; exit 1 ;;
esac

mkdir -p "$WORK/DEBIAN" "$WORK/usr/bin" "$WORK/usr/share/doc/bolthole" "$OUTPUT"
sed "s/@VERSION@/$BOLTHOLE_VERSION/g" "$ROOT/packaging/control.in" > "$WORK/DEBIAN/control"
install -m 0755 "$ROOT/bin/bolthole" "$WORK/usr/bin/bolthole"
install -m 0644 "$ROOT/README.md" "$WORK/usr/share/doc/bolthole/README.md"
install -m 0644 "$ROOT/docs/SETUP.md" "$WORK/usr/share/doc/bolthole/SETUP.md"
install -m 0644 "$ROOT/docs/RECOVERY_KIT.md" "$WORK/usr/share/doc/bolthole/RECOVERY_KIT.md"

# mktemp respects the caller's umask, so normalize package directory modes.
find "$WORK" -type d -exec chmod 0755 {} +
# Normalize timestamps so repeated builds are byte-for-byte stable.
find "$WORK" -print0 | xargs -0 touch --date="@$SOURCE_DATE_EPOCH"

dpkg-deb --root-owner-group --build "$WORK" "$OUTPUT/bolthole_${BOLTHOLE_VERSION}_all.deb"
printf 'Built %s\n' "$OUTPUT/bolthole_${BOLTHOLE_VERSION}_all.deb"
