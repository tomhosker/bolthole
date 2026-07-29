#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
DATA="$ROOT/tests/integration/data"
TEST_PASSWORD=password123
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/bolthole-integration.XXXXXX")
export BOLTHOLE_MOUNT_ROOT="$TEST_ROOT/mount"

[ "$(id -u)" -eq 0 ] || {
    echo "Integration test mounts real encrypted volumes; run it with sudo." >&2
    exit 1
}

cleanup() {
    for name in version-a version-b version-c version-d; do
        "$ROOT/bin/bolthole" unmount --vault-name "$name" >/dev/null 2>&1 || true
    done
    rm -rf -- "$TEST_ROOT"
}
trap cleanup EXIT HUP INT TERM

mount_fixture() {
    volume=$1
    name=$2
    printf '%s\n' "$TEST_PASSWORD" |
        "$ROOT/bin/bolthole" mount "$volume" \
            --vault-name "$name" --password-stdin >/dev/null
}

# Clone A while it is unmounted. D is disposable and exists only for this test.
cp "$DATA/version_a.hc" "$TEST_ROOT/version_d.hc"

mount_fixture "$DATA/version_a.hc" version-a
mount_fixture "$DATA/version_b.hc" version-b
mount_fixture "$DATA/version_c.hc" version-c
mount_fixture "$TEST_ROOT/version_d.hc" version-d

"$ROOT/bin/bolthole" compare version-a version-b |
    grep -F 'Vaults version-a and version-b are identical.' >/dev/null

if differences=$("$ROOT/bin/bolthole" compare version-a version-c 2>&1); then
    echo "version_a and version_c were reported as identical" >&2
    exit 1
fi

difference_count=$(printf '%s\n' "$differences" |
    grep -c "^File '/.*' in vault 'version-a' differs from file '/.*' in vault 'version-c'\\.$")
[ "$difference_count" -eq 1 ] || {
    echo "Expected exactly one differing file, got:" >&2
    printf '%s\n' "$differences" >&2
    exit 1
}
left_relative=$(printf '%s\n' "$differences" |
    sed -n "s|^File '/\\(.*\\)' in vault 'version-a' differs from file '/.*' in vault 'version-c'\\.$|\\1|p")
right_relative=$(printf '%s\n' "$differences" |
    sed -n "s|^File '/.*' in vault 'version-a' differs from file '/\\(.*\\)' in vault 'version-c'\\.$|\\1|p")
[ -n "$left_relative" ] && [ "$left_relative" = "$right_relative" ] || {
    echo "Comparison did not identify one matching relative path:" >&2
    printf '%s\n' "$differences" >&2
    exit 1
}
[ "$left_relative" = images/image.jpg ] || {
    echo "Expected /images/image.jpg to be the sole difference, got:" >&2
    printf '%s\n' "$differences" >&2
    exit 1
}

printf '%s\n' "$differences"

missing_path=documents/nested/checklist.txt
rm -- "$BOLTHOLE_MOUNT_ROOT/version-d/$missing_path"
if missing_output=$("$ROOT/bin/bolthole" compare version-a version-d 2>&1); then
    echo "A vault with an absent file was reported as identical" >&2
    exit 1
fi
expected_missing="Path '/$missing_path' exists only in vault 'version-a'."
printf '%s\n' "$missing_output" | grep -Fx "$expected_missing" >/dev/null || {
    echo "Missing-file comparison did not report the expected full path:" >&2
    printf '%s\n' "$missing_output" >&2
    exit 1
}

printf '%s\n' "$missing_output"

"$ROOT/bin/bolthole" sync version-a version-d --apply
"$ROOT/bin/bolthole" compare version-a version-d |
    grep -F 'Vaults version-a and version-d are identical.' >/dev/null
[ -f "$BOLTHOLE_MOUNT_ROOT/version-d/$missing_path" ] || {
    echo "Synchronization did not restore /$missing_path" >&2
    exit 1
}

echo "Integration comparison and synchronization tests passed."
