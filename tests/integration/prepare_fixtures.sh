#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
DATA="$ROOT/tests/integration/data"
TEST_PASSWORD=password123
TEST_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/bolthole-fixture-preparation.XXXXXX")
export BOLTHOLE_MOUNT_ROOT="$TEST_ROOT/mount"

[ "$(id -u)" -eq 0 ] || {
    echo "Fixture preparation modifies mounted encrypted volumes; run it with sudo." >&2
    exit 1
}

cleanup() {
    for name in version-a version-b version-c; do
        "$ROOT/bin/bolthole" unmount --vault-name "$name" >/dev/null 2>&1 || true
    done
    rm -rf -- "$TEST_ROOT"
}
trap cleanup EXIT HUP INT TERM

mount_fixture() {
    fixture=$1
    name=$2
    printf '%s\n' "$TEST_PASSWORD" |
        "$ROOT/bin/bolthole" mount "$DATA/$fixture" \
            --vault-name "$name" --password-stdin >/dev/null
}

populate_fixture() {
    name=$1
    vault="$BOLTHOLE_MOUNT_ROOT/$name"

    # Desktop file managers may create per-user trash directories on mounted
    # removable filesystems. They are not part of the deliberate test fixture.
    find "$vault" -mindepth 1 -maxdepth 1 -type d -name '.Trash-*' \
        -exec rm -rf -- {} +

    mkdir -p \
        "$vault/documents/nested" \
        "$vault/images" \
        "$vault/metadata" \
        "$vault/empty-directory"

    if [ -f "$vault/image.jpg" ]; then
        mv "$vault/image.jpg" "$vault/images/image.jpg"
    fi
    [ -f "$vault/images/image.jpg" ] || {
        echo "Missing image.jpg in fixture $name" >&2
        exit 1
    }

    printf '%s\n' \
        'These files are disposable Bolthole integration-test data.' \
        > "$vault/readme.txt"
    printf '%s\n' \
        'A short note used to exercise a directory path.' \
        > "$vault/documents/notes.txt"
    printf '%s\n' \
        '[x] Mount encrypted fixtures' \
        '[x] Compare nested paths' \
        > "$vault/documents/nested/checklist.txt"
    printf '%s\n' \
        'fixture-format=1' \
        > "$vault/metadata/fixture.properties"
}

mount_fixture version_a.hc version-a
mount_fixture version_b.hc version-b
mount_fixture version_c.hc version-c

populate_fixture version-a
populate_fixture version-b
populate_fixture version-c

echo "Integration fixtures prepared. Unmounting them now."
