#!/usr/bin/env bash
set -euo pipefail
# Ejecutar en REWIND con la cuenta habitual, sin sudo.
DIR_SERVIDOR="${1:-$HOME/mf0489}"
DOMINIO='videoclub.rewind.test'
if [ "$(id -u)" = 0 ]; then
  echo 'Utiliza tu cuenta habitual de REWIND, sin sudo.'; exit 1
fi
if [ -e "$DIR_SERVIDOR/servidor.key" ] || [ -e "$DIR_SERVIDOR/servidor.csr" ]; then
  echo 'Ya existe una clave o CSR. No se sobrescribe.'; exit 1
fi
umask 077
mkdir -p "$DIR_SERVIDOR"
chmod 700 "$DIR_SERVIDOR"
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 \
  -out "$DIR_SERVIDOR/servidor.key"
chmod 600 "$DIR_SERVIDOR/servidor.key"
openssl req -new -sha256 -key "$DIR_SERVIDOR/servidor.key" \
  -out "$DIR_SERVIDOR/servidor.csr" -subj "/CN=$DOMINIO" \
  -addext "subjectAltName=DNS:$DOMINIO"
openssl req -in "$DIR_SERVIDOR/servidor.csr" -noout -verify -subject
echo 'Transfiere únicamente servidor.csr a Kali; conserva la clave en REWIND.'
