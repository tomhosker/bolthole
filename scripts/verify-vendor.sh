#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
RELEASE="$ROOT/vendor/veracrypt/1.26.29"
KEYRING="$RELEASE/trust/VeraCrypt_PGP_public_key.gpg"
SIGNATURES="$RELEASE/signatures"

command -v gpgv >/dev/null 2>&1 || {
    echo "gpgv is required to verify the recovery kit." >&2
    exit 1
}

verify() {
    file=$1
    signature="$SIGNATURES/$(basename "$file").sig"
    [ -f "$file" ] || { echo "Missing archived file: $file" >&2; exit 1; }
    [ -f "$signature" ] || { echo "Missing signature: $signature" >&2; exit 1; }
    gpgv --keyring "$KEYRING" "$signature" "$file"
}

verify "$RELEASE/trust/veracrypt-1.26.29-sha256sum.txt"
verify "$RELEASE/source/VeraCrypt_1.26.29_Source.tar.bz2"
for package in "$RELEASE/packages"/*.deb; do
    verify "$package"
done

# The signed upstream manifest is a second integrity check on archived assets.
for file in "$RELEASE/packages"/*.deb "$RELEASE/source/VeraCrypt_1.26.29_Source.tar.bz2"; do
    expected=$(awk -v name="$(basename "$file")" '
        { gsub(/\r$/, "", $2) }
        $2 == name { print tolower($1) }
    ' "$RELEASE/trust/veracrypt-1.26.29-sha256sum.txt")
    [ -n "$expected" ] || { echo "No upstream checksum for $file" >&2; exit 1; }
    actual=$(sha256sum "$file" | awk '{ print $1 }')
    [ "$actual" = "$expected" ] || { echo "Checksum mismatch: $file" >&2; exit 1; }
done

echo "VeraCrypt recovery kit verified."
