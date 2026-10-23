#!/usr/bin/env bash
set -euo pipefail
# Ejecutar en Kali con la cuenta habitual. OpenSSL pide la contraseña.
DIR_CA="${1:-$HOME/ca_root-pki/ca}"
if [ "$(id -u)" = 0 ]; then
  echo 'Utiliza tu cuenta habitual de Kali, sin sudo.'; exit 1
fi
if [ -e "$DIR_CA/private/ca.key" ] || [ -e "$DIR_CA/ca.crt" ]; then
  echo 'Ya existe una clave o certificado de CA. No se sobrescribe.'; exit 1
fi
umask 077
mkdir -p "$DIR_CA/private" "$DIR_CA/solicitudes" "$DIR_CA/emitidos"
chmod 700 "$DIR_CA/private"
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 \
  -aes-256-cbc -out "$DIR_CA/private/ca.key"
chmod 600 "$DIR_CA/private/ca.key"
openssl req -new -x509 -sha256 -days 3650 \
  -key "$DIR_CA/private/ca.key" -out "$DIR_CA/ca.crt" \
  -subj '/C=ES/O=REWIND 1999/CN=REWIND 1999 CA de laboratorio' \
  -addext 'basicConstraints=critical,CA:TRUE,pathlen:0' \
  -addext 'keyUsage=critical,keyCertSign,cRLSign' \
  -addext 'subjectKeyIdentifier=hash'
openssl verify -CAfile "$DIR_CA/ca.crt" "$DIR_CA/ca.crt"
echo "CA creada en $DIR_CA. Su clave privada no sale de Kali."
