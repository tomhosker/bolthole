#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TMP=${TMPDIR:-/tmp}/bolthole-test-$$
trap 'rm -rf -- "$TMP"' EXIT HUP INT TERM
mkdir -p "$TMP/bin" "$TMP/mount" "$TMP/source"
: > "$TMP/source/example"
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
"$ROOT/bin/bolthole" mount "$TMP/volume.hc" >/dev/null
grep -F "veracrypt --text --mount $TMP/volume.hc $TMP/mount/bolthole-vault" "$CALLS" >/dev/null

: > "$MOUNTED"
"$ROOT/bin/bolthole" sync "$TMP/source" >/dev/null
grep -F -- '--dry-run' "$CALLS" >/dev/null
"$ROOT/bin/bolthole" sync "$TMP/source" --apply --delete >/dev/null
grep -F -- '--delete --' "$CALLS" >/dev/null

"$ROOT/bin/bolthole" unmount >/dev/null
grep -F "veracrypt --text --dismount $TMP/mount/bolthole-vault" "$CALLS" >/dev/null

rm -f "$MOUNTED"
"$ROOT/bin/bolthole" mount "$TMP/volume.hc" --vault-name records >/dev/null
grep -F "veracrypt --text --mount $TMP/volume.hc $TMP/mount/records" "$CALLS" >/dev/null

if "$ROOT/bin/bolthole" sync "$TMP/source" --vault-name '../escape' >/dev/null 2>&1; then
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
echo "All tests passed."
