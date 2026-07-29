#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/../.." && pwd)
TMP=${TMPDIR:-/tmp}/bolthole-test-$$
trap 'rm -rf -- "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/bin" "$TMP/mount"
: > "$TMP/volume.hc"

cat > "$TMP/bin/veracrypt" <<'EOF'
#!/bin/sh
printf 'veracrypt %s\n' "$*" >> "$CALLS"
EOF
cat > "$TMP/bin/mountpoint" <<'EOF'
#!/bin/sh
[ -f "$MOUNTED" ]
EOF
cat > "$TMP/bin/rsync" <<'EOF'
#!/bin/sh
printf 'rsync %s\n' "$*" >> "$CALLS"
EOF
chmod +x "$TMP/bin/veracrypt" "$TMP/bin/mountpoint" "$TMP/bin/rsync"

export PATH="$TMP/bin:$PATH" CALLS="$TMP/calls" MOUNTED="$TMP/mounted"
export BOLTHOLE_MOUNT_ROOT="$TMP/mount"

"$ROOT/bin/bolthole" check >/dev/null
"$ROOT/bin/bolthole" mount "$TMP/volume.hc" --vault-name left >/dev/null
grep -F "veracrypt --text --mount $TMP/volume.hc $TMP/mount/left" "$CALLS" >/dev/null

: > "$MOUNTED"
mkdir "$TMP/mount/right"
"$ROOT/bin/bolthole" sync left right >/dev/null
grep -F -- '--dry-run' "$CALLS" >/dev/null
"$ROOT/bin/bolthole" sync left right --apply --delete >/dev/null
grep -F -- '--delete --' "$CALLS" >/dev/null
grep -F -- "$TMP/mount/left/ $TMP/mount/right/" "$CALLS" >/dev/null

if "$ROOT/bin/bolthole" sync left left >/dev/null 2>&1; then
    echo "vault was allowed to synchronize to itself" >&2
    exit 1
fi

"$ROOT/bin/bolthole" unmount --vault-name left >/dev/null
grep -F "veracrypt --text --dismount $TMP/mount/left" "$CALLS" >/dev/null

rm -f "$MOUNTED"
"$ROOT/bin/bolthole" mount "$TMP/volume.hc" --vault-name records >/dev/null
grep -F "veracrypt --text --mount $TMP/volume.hc $TMP/mount/records" "$CALLS" >/dev/null
"$ROOT/bin/bolthole" mount "$TMP/volume.hc" \
    --vault-name stdin-test --password-stdin </dev/null >/dev/null
grep -F -- '--non-interactive --stdin --pim=0 --keyfiles= --protect-hidden=no' \
    "$CALLS" >/dev/null

if "$ROOT/bin/bolthole" sync records '../escape' >/dev/null 2>&1; then
    echo "unsafe vault name was accepted" >&2
    exit 1
fi

mkdir "$TMP/mount/already-there"
if "$ROOT/bin/bolthole" mount "$TMP/volume.hc" --vault-name already-there >/dev/null 2>&1; then
    echo "existing vault path was reused" >&2
    exit 1
fi

if "$ROOT/bin/bolthole" mount "$TMP/volume.hc" old-positional-name >/dev/null 2>&1; then
    echo "positional vault name was accepted" >&2
    exit 1
fi

generated_output=$("$ROOT/bin/bolthole" mount "$TMP/volume.hc")
generated_name=$(printf '%s\n' "$generated_output" |
    sed -n 's/^Vault name: //p')
case "$generated_name" in
    bolthole-vault.??????) ;;
    *) echo "unexpected generated vault name: $generated_name" >&2; exit 1 ;;
esac
[ -d "$TMP/mount/$generated_name" ]

mkdir -p "$TMP/mount/compare-a" "$TMP/mount/compare-b" "$TMP/mount/compare-c"
printf 'same\n' > "$TMP/mount/compare-a/file.txt"
printf 'same\n' > "$TMP/mount/compare-b/file.txt"
printf 'different\n' > "$TMP/mount/compare-c/file.txt"
: > "$MOUNTED"
"$ROOT/bin/bolthole" compare compare-a compare-b |
    grep -F 'Vaults compare-a and compare-b are identical.' >/dev/null
if output=$("$ROOT/bin/bolthole" compare compare-a compare-c 2>&1); then
    echo "different vaults were reported as identical" >&2
    exit 1
fi
printf '%s\n' "$output" |
    grep -F "File '/file.txt' in vault 'compare-a' differs from file '/file.txt' in vault 'compare-c'." >/dev/null

mkdir "$TMP/mount/compare-a/nested" "$TMP/mount/compare-b/nested"
printf 'present\n' > "$TMP/mount/compare-a/nested/missing.txt"
if output=$("$ROOT/bin/bolthole" compare compare-a compare-b 2>&1); then
    echo "absent file was not detected" >&2
    exit 1
fi
printf '%s\n' "$output" |
    grep -Fx "Path '/nested/missing.txt' exists only in vault 'compare-a'." >/dev/null

mkdir -p "$TMP/all-mount/one" "$TMP/all-mount/two"
BOLTHOLE_MOUNT_ROOT="$TMP/all-mount" \
    "$ROOT/bin/bolthole" unmount >/dev/null
grep -Fx 'veracrypt --text --unmount' "$CALLS" >/dev/null
[ ! -e "$TMP/all-mount/one" ] && [ ! -e "$TMP/all-mount/two" ]
echo "All tests passed."
