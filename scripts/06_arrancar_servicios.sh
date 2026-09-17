#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
sudo docker compose config --quiet
sudo docker compose up -d db
echo "Esperando a que MariaDB acepte conexiones..."
lista=false
for intento in $(seq 1 60); do
  if sudo docker compose exec -T db healthcheck.sh --connect --innodb_initialized >/dev/null 2>&1; then lista=true; break; fi
  sleep 2
done
if [ "$lista" != true ]; then echo 'MariaDB no está lista. Revisa sudo docker compose logs db.'; exit 1; fi
sudo docker compose up -d wordpress
for intento in $(seq 1 60); do
  codigo=$(curl --silent --output /dev/null --write-out '%{http_code}' http://127.0.0.1:8080/ || true)
  case "$codigo" in 200|301|302) echo "WordPress responde: HTTP $codigo"; exit 0;; esac
  sleep 2
done
echo 'WordPress no está disponible. Revisa sudo docker compose logs wordpress.'
exit 1
