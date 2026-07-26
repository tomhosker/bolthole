#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
TMP=$(mktemp -d "${TMPDIR:-/tmp}/bolthole-packaging-test.XXXXXX")
trap 'rm -rf -- "$TMP"' EXIT HUP INT TERM
VENDOR="$ROOT/vendor/veracrypt/1.26.29/packages"
VERSION=$(cat "$ROOT/VERSION")

test_bundle() {
    vendor_package=$1
    target=$2
    expected_architecture=$3
    extract_vendor="$TMP/vendor-$target"
    extract_bundle="$TMP/bundle-$target"
    control_vendor="$TMP/vendor-control-$target"
    control_bundle="$TMP/bundle-control-$target"

    "$ROOT/scripts/build-bundle.sh" "$vendor_package" "$target" "$TMP" >/dev/null
    package="$TMP/bolthole_${VERSION}_${target}.deb"

    [ "$(dpkg-deb -f "$package" Package)" = bolthole ]
    [ "$(dpkg-deb -f "$package" Architecture)" = "$expected_architecture" ]
    dpkg-deb -f "$package" Provides | grep -F 'veracrypt-console' >/dev/null
    dpkg-deb -f "$package" Conflicts | grep -F 'veracrypt-console' >/dev/null
    dpkg-deb -f "$package" Depends | grep -F 'rsync' >/dev/null
    dpkg-deb --contents "$package" | grep -F './usr/bin/bolthole' >/dev/null
    dpkg-deb --contents "$package" | grep -F './usr/bin/veracrypt' >/dev/null

    dpkg-deb --extract "$vendor_package" "$extract_vendor"
    dpkg-deb --extract "$package" "$extract_bundle"
    cmp "$extract_vendor/usr/bin/veracrypt" "$extract_bundle/usr/bin/veracrypt"

    dpkg-deb --control "$vendor_package" "$control_vendor"
    dpkg-deb --control "$package" "$control_bundle"
    cmp "$control_vendor/postinst" "$control_bundle/postinst"
    cmp "$control_vendor/prerm" "$control_bundle/prerm"
}

test_bundle \
    "$VENDOR/veracrypt-console-1.26.29-Ubuntu-24.04-amd64.deb" \
    ubuntu24.04_amd64 amd64
test_bundle \
    "$VENDOR/veracrypt-console-1.26.29-Ubuntu-24.04-arm64.deb" \
    ubuntu24.04_arm64 arm64
test_bundle \
    "$VENDOR/veracrypt-console-1.26.29-Debian-13-arm64.deb" \
    debian13_arm64 arm64

"$ROOT/scripts/build-bundle.sh" \
    "$VENDOR/veracrypt-console-1.26.29-Ubuntu-24.04-amd64.deb" \
    reproducibility "$TMP/reproducibility" >/dev/null
cmp \
    "$TMP/bolthole_${VERSION}_ubuntu24.04_amd64.deb" \
    "$TMP/reproducibility/bolthole_${VERSION}_reproducibility.deb"
echo "Packaging tests passed."
