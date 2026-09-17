#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
DEST="private/registros/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$DEST"
sudo docker compose logs --no-color --timestamps > "$DEST/contenedores.txt" 2>&1
sudo journalctl -u ssh -u docker -u suricata --since '24 hours ago' --no-pager > "$DEST/servicios.txt"
sudo cp /var/log/suricata/fast.log /var/log/suricata/eve.json "$DEST/"
OWNER="${SUDO_USER:-$(id -un)}"
sudo chown -R "$(id -u "$OWNER"):$(id -g "$OWNER")" private/registros
chmod 700 "$DEST"
chmod 600 "$DEST"/*
(cd "$DEST"; sha256sum contenedores.txt servicios.txt fast.log eve.json > SHA256SUMS; sha256sum -c SHA256SUMS)
echo "Registros conservados en $DEST. Copia esta carpeta privada fuera de la VM."
