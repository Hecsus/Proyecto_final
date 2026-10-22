#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
DOMINIO="videoclub.rewind.test"
CA_CERT="/etc/ssl/mf0489/ca.crt"
if [ ! -r "$CA_CERT" ]; then
  echo "Falta el certificado público de la CA: $CA_CERT. Completa primero la fase 2."
  exit 1
fi
sudo docker compose config --quiet
sudo docker compose up -d db
echo "Esperando a que MariaDB acepte conexiones..."
lista=false
for intento in $(seq 1 60); do
  if sudo docker compose exec -T db healthcheck.sh --connect --innodb_initialized >/dev/null 2>&1; then lista=true; break; fi
  sleep 2
done
if [ "$lista" != true ]; then echo 'MariaDB no está lista. Revisa sudo docker compose logs db.'; exit 1; fi
sudo docker compose up -d wordpress reverse-proxy
sudo docker compose exec -T reverse-proxy nginx -t
for intento in $(seq 1 60); do
  codigo=$(curl --fail --silent --connect-timeout 3 --max-time 10 \
    --cacert "$CA_CERT" --resolve "${DOMINIO}:443:127.0.0.1" \
    --output /dev/null --write-out '%{http_code}' "https://${DOMINIO}/" || true)
  if [ "$codigo" = 200 ]; then
    echo "WordPress responde mediante HTTPS: HTTP $codigo; CA y nombre verificados."
    exit 0
  fi
  sleep 2
done
echo 'HTTPS no está disponible. Revisa sudo docker compose logs reverse-proxy wordpress.'
exit 1
