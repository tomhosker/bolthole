#!/bin/sh
set -eu

[ "$#" -eq 3 ] || {
    echo "Usage: select-vendor.sh OS_ID OS_VERSION DEBIAN_ARCHITECTURE" >&2
    exit 2
}

case "$1:$2:$3" in
    ubuntu:24.04:amd64)
        echo veracrypt-console-1.26.29-Ubuntu-24.04-amd64.deb ;;
    ubuntu:24.04:arm64)
        echo veracrypt-console-1.26.29-Ubuntu-24.04-arm64.deb ;;
    debian:13:arm64|raspbian:13:arm64)
        echo veracrypt-console-1.26.29-Debian-13-arm64.deb ;;
    *)
        echo "Unsupported target: $1 $2 $3" >&2
        exit 1 ;;
esac
