#!/bin/sh
set -eu

# THM puede arrancar la OVA con menos memoria y sin activar el swap de VMware.
if swapon --noheadings --show=NAME | grep -qx /swapfile; then
    exit 0
fi

if [ ! -f /swapfile ]; then
    fallocate -l 1G /swapfile
    chmod 600 /swapfile
    mkswap /swapfile
fi

swapon /swapfile
