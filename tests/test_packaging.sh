#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d "${TMPDIR:-/tmp}/bolthole-packaging-test.XXXXXX")
trap 'rm -rf -- "$TMP"' EXIT HUP INT TERM

SOURCE_DATE_EPOCH=1784934000 "$ROOT/scripts/build-package.sh" "$TMP" >/dev/null
package="$TMP/bolthole_$(cat "$ROOT/VERSION")_all.deb"

[ "$(dpkg-deb -f "$package" Package)" = bolthole ]
[ "$(dpkg-deb -f "$package" Architecture)" = all ]
dpkg-deb -f "$package" Depends | grep -F 'veracrypt-console' >/dev/null
dpkg-deb --contents "$package" | grep -F './usr/bin/bolthole' >/dev/null

[ "$("$ROOT/scripts/select-vendor.sh" ubuntu 24.04 amd64)" = \
    veracrypt-console-1.26.29-Ubuntu-24.04-amd64.deb ]
[ "$("$ROOT/scripts/select-vendor.sh" ubuntu 24.04 arm64)" = \
    veracrypt-console-1.26.29-Ubuntu-24.04-arm64.deb ]
[ "$("$ROOT/scripts/select-vendor.sh" raspbian 13 arm64)" = \
    veracrypt-console-1.26.29-Debian-13-arm64.deb ]
if "$ROOT/scripts/select-vendor.sh" raspbian 13 armhf >/dev/null 2>&1; then
    echo "Unsupported armhf target was accepted" >&2
    exit 1
fi
echo "Packaging tests passed."
