#!/usr/bin/env bash
set -euo pipefail
# Ejecutar en Kali. La CSR ya debe estar en solicitudes/servidor.csr.
DIR_CA="${1:-$HOME/ca_root-pki/ca}"
PROYECTO="$(cd "$(dirname "$0")/../.." && pwd)"
CSR="$DIR_CA/solicitudes/servidor.csr"
CERT="$DIR_CA/emitidos/servidor.crt"
if [ "$(id -u)" = 0 ]; then
  echo 'Utiliza tu cuenta habitual de Kali, sin sudo.'; exit 1
fi
if [ -e "$CERT" ]; then
  echo 'Ya existe el certificado emitido. No se sobrescribe.'; exit 1
fi
test -r "$DIR_CA/ca.crt"
test -r "$DIR_CA/private/ca.key"
openssl req -in "$CSR" -noout -verify -subject
openssl req -in "$CSR" -noout -text
if [ "$(openssl req -in "$CSR" -noout -subject -nameopt RFC2253)" != 'subject=CN=videoclub.rewind.test' ]; then
  echo 'El nombre de la CSR no corresponde al videoclub.'; exit 1
fi
grep -Fx 'subjectAltName=DNS:videoclub.rewind.test' "$PROYECTO/pki/servidor.ext" >/dev/null
read -r -p 'He revisado la CSR y su SAN. ¿Firmar para este laboratorio? [s/N] ' RESPUESTA
if [ "$RESPUESTA" != s ] && [ "$RESPUESTA" != S ]; then
  echo 'Firma cancelada.'; exit 1
fi
umask 077
mkdir -p "$DIR_CA/emitidos"
openssl x509 -req -in "$CSR" -CA "$DIR_CA/ca.crt" \
  -CAkey "$DIR_CA/private/ca.key" -CAcreateserial \
  -out "$CERT" -days 365 -sha256 -extfile "$PROYECTO/pki/servidor.ext"
openssl verify -CAfile "$DIR_CA/ca.crt" -purpose sslserver \
  -verify_hostname videoclub.rewind.test "$CERT"
echo 'Devuelve servidor.crt y ca.crt a REWIND. No transfieras ca.key.'
