#!/usr/bin/env bash
set -euo pipefail
# Ejecutar desde Kali solo contra REWIND, dentro del laboratorio autorizado.
IP_SERVIDOR="${1:?Indica la IP comprobada de REWIND como primer argumento}"
CA_CERT="${2:-$HOME/ca_root-pki/ca/ca.crt}"
DOMINIO='videoclub.rewind.test'
test -r "$CA_CERT"
echo 'Redirección HTTP: revisar respuesta 301 y destino HTTPS'
curl --noproxy '*' --silent --show-error --connect-timeout 5 --max-time 15 \
  -I --resolve "$DOMINIO:80:$IP_SERVIDOR" "http://$DOMINIO/"
echo 'Portada HTTPS: confianza y nombre verificados'
CODIGO=$(curl --noproxy '*' --fail --silent --show-error --connect-timeout 5 --max-time 15 \
  --cacert "$CA_CERT" --resolve "$DOMINIO:443:$IP_SERVIDOR" \
  --output /dev/null --write-out '%{http_code}' "https://$DOMINIO/")
echo "HTTPS: HTTP $CODIGO"
if [ "$CODIGO" != 200 ]; then
  echo 'La portada no devuelve 200. Revisa los logs antes de continuar.'; exit 1
fi
for PROTOCOLO in -tls1_2 -tls1_3; do
  echo "Comprobación $PROTOCOLO"
  timeout 15 openssl s_client -connect "$IP_SERVIDOR:443" -servername "$DOMINIO" \
    -CAfile "$CA_CERT" -verify_hostname "$DOMINIO" -verify_return_error \
    "$PROTOCOLO" -brief </dev/null
done
echo 'Para comparar HTTP/HTTPS y correlacionar Suricata con Nginx, seguir la fase 4.'
