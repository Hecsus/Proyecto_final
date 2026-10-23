#!/usr/bin/env bash
set -euo pipefail
# Ejecutar en REWIND. Se pueden indicar otras rutas para una copia de prueba.
CA_CERT="${1:-/etc/ssl/mf0489/ca.crt}"
CERT="${2:-/etc/ssl/certs/servidor.crt}"
CLAVE="${3:-/etc/ssl/private/servidor.key}"
echo 'Cadena, uso de servidor y nombre correcto'
openssl verify -CAfile "$CA_CERT" -purpose sslserver \
  -verify_hostname videoclub.rewind.test "$CERT"
echo 'Datos públicos y vigencia'
openssl x509 -in "$CERT" -noout -subject -issuer -dates -ext subjectAltName
openssl x509 -in "$CERT" -noout -checkend 0
echo 'Prueba sin indicar nuestra CA'
if openssl verify -purpose sslserver -verify_hostname videoclub.rewind.test "$CERT"; then
  echo 'La CA ya es de confianza en este entorno; documenta esta circunstancia.'
else
  echo 'La verificación sin CA ha fallado. Conserva e interpreta el error anterior.'
fi
echo 'Prueba negativa de nombre'
if openssl verify -CAfile "$CA_CERT" -purpose sslserver \
  -verify_hostname servidor-equivocado.test "$CERT"; then
  echo 'ERROR: se aceptó un nombre que no corresponde.'; exit 1
fi
echo 'Comparación de claves públicas; no se muestra la clave privada'
if [ -r "$CLAVE" ]; then
  HASH_CLAVE=$(openssl pkey -in "$CLAVE" -pubout -outform DER | openssl dgst -sha256)
else
  HASH_CLAVE=$(sudo openssl pkey -in "$CLAVE" -pubout -outform DER | openssl dgst -sha256)
fi
HASH_CERT=$(openssl x509 -in "$CERT" -pubkey -noout | openssl pkey -pubin -outform DER | openssl dgst -sha256)
printf 'Clave pública derivada: %s\nClave pública del certificado: %s\n' "$HASH_CLAVE" "$HASH_CERT"
if [ "$HASH_CLAVE" != "$HASH_CERT" ]; then
  echo 'ERROR: la clave no corresponde al certificado.'; exit 1
fi
echo 'Correspondencia de claves públicas: correcta.'
