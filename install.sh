#!/bin/sh

# Install the non-cryptographic runtime dependencies. VeraCrypt must be
# installed separately from a package verified against its publisher's
# signature; see docs/SETUP.md.
set -eu

command -v apt-get >/dev/null 2>&1 || {
    echo "This installer currently supports apt-based systems only." >&2
    exit 1
}

sudo apt-get update
sudo apt-get install --yes rsync

if ! command -v veracrypt >/dev/null 2>&1; then
    echo "rsync installed. VeraCrypt is still required; follow docs/SETUP.md."
else
    echo "Bolthole dependencies are available. Run: ./bin/bolthole check"
fi
