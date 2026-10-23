# Fase 2 — PKI con OpenSSL

Proyecto REWIND 1999 · Daniel León Martínez · Individual.

**Estado: ejecutada y verificada en el laboratorio.** CA en Kali (192.168.133.129) y servidor REWIND en Ubuntu (192.168.133.133). Las instrucciones permiten repetir el procedimiento con claves nuevas; no volver a generar ni sobrescribir las claves existentes. Las salidas reales están enlazadas al final.

Los pasos manuales de esta guía también están organizados en [scripts didácticos de PF89](../../scripts/pf89/README.md). Lee primero qué equipo corresponde a cada uno. La CA y la clave del servidor actuales no deben regenerarse.

## 1. Qué vamos a construir

Una PKI permite identificar al servidor mediante un certificado firmado por una autoridad certificadora (CA). La CA del laboratorio será nuestra emisora. El navegador necesitará confiar en su certificado público para validar la web sin excepciones.

| Entorno | Función | Archivos |
|---|---|---|
| A: administración Linux independiente | Crear la CA y firmar solicitudes | ca.key privada, ca.crt, CSR recibidas y certificados emitidos |
| B: Ubuntu de PF89 | Crear la clave y solicitud del servidor; alojar después HTTPS | servidor.key privada, servidor.csr, servidor.crt y ca.crt |

A queda fuera de la VM del proyecto. Nunca se copia `ca.key` a B. Tampoco se envía `servidor.key` a A. La CSR contiene la clave pública y los datos solicitados, no la clave privada.

El nombre propuesto es `videoclub.rewind.test`, utilizado de forma coherente en el CN y el SAN. Es un nombre del laboratorio. La resolución del nombre en el cliente se configurará cuando se prepare HTTPS; emitir un certificado no crea un registro DNS.

| Elemento | Selección | Motivo |
|---|---|---|
| Clave CA | RSA 4096, cifrada con AES-256 | Requisito del ejercicio; proteger la clave de firma |
| Clave servidor | RSA 3072, permiso 600 | Requisito del ejercicio; acceso restringido al propietario |
| Firma | SHA-256 | Algoritmo indicado en el procedimiento |
| Vigencia CA / servidor | 3650 / 365 días | Valores del laboratorio; revisar las fechas reales al emitir |
| SAN | DNS:videoclub.rewind.test | Nombre que debe comprobar el cliente |

## 2. Comprobación inicial en A y B

Ejecutar en ambos entornos:

```bash
openssl version
date -Is
```

Guardar la salida real en las evidencias, identificando el entorno. Comprobar que el reloj es correcto: una fecha incorrecta puede hacer que un certificado parezca caducado o todavía no válido. Si OpenSSL no está instalado, instalarlo mediante los paquetes de Ubuntu antes de continuar.

## 3. Crear la CA en A

Usar una cuenta de administración del laboratorio, sin ejecutar estos pasos en B:

```bash
umask 077
mkdir -p ~/ca_root-pki/ca/{private,solicitudes,emitidos}
cd ~/ca_root-pki/ca
chmod 700 private
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 \
  -aes-256-cbc -out private/ca.key
chmod 600 private/ca.key
openssl pkey -in private/ca.key -check -noout
```

OpenSSL pedirá una contraseña para cifrar la clave. Se guardará por separado y no aparecerá en capturas ni en GitHub. El directorio privado tiene permiso 700 y pertenece a la cuenta de la CA. El permiso 600 permite leer y escribir únicamente al propietario, sin acceso para el grupo ni para otros usuarios.

Crear el certificado raíz:

```bash
openssl req -new -x509 -sha256 -days 3650 \
  -key private/ca.key -out ca.crt \
  -subj '/C=ES/O=REWIND 1999/CN=REWIND 1999 CA de laboratorio' \
  -addext 'basicConstraints=critical,CA:TRUE,pathlen:0' \
  -addext 'keyUsage=critical,keyCertSign,cRLSign' \
  -addext 'subjectKeyIdentifier=hash'
openssl x509 -in ca.crt -text -noout
openssl verify -CAfile ca.crt ca.crt
```

En un certificado raíz autofirmado, Subject e Issuer coinciden. `CA:TRUE` permite actuar como CA; `pathlen:0` impide emitir CA subordinadas en una cadena válida, pero permite firmar certificados de servidor; `keyCertSign` permite firmar certificados. La verificación anterior comprueba el certificado usando esa CA como confianza explícita: no instala confianza en el navegador.

## 4. Crear la clave y la CSR en B

En Ubuntu PF89, trabajar con la cuenta habitual del laboratorio. Crear primero una carpeta temporal de usuario:

```bash
umask 077
mkdir -p ~/mf0489
chmod 700 ~/mf0489
cd ~/mf0489
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out servidor.key
chmod 600 servidor.key
openssl pkey -in servidor.key -check -noout
openssl req -new -sha256 -key servidor.key -out servidor.csr \
  -subj '/CN=videoclub.rewind.test' \
  -addext 'subjectAltName=DNS:videoclub.rewind.test'
openssl req -in servidor.csr -text -noout -verify
```

La clave del servidor no lleva contraseña para permitir que Nginx arranque sin intervención. Se protege mediante propietario y permisos. La CSR debe mostrar el nombre y SAN correctos y una firma válida. No ejecutar otra vez la generación sobre claves existentes: primero revisar qué archivos existen.

Transferir **solo servidor.csr** a `~/ca_root-pki/ca/solicitudes/` de A mediante SSH/SCP. Las direcciones y cuentas se anotarán después de comprobar ambos entornos. La CSR se encuentra en la carpeta personal del usuario y puede transferirse sin abrir SSH de root. Por ejemplo: `scp ~/mf0489/servidor.csr USUARIO_CA@IP_CA:~/ca_root-pki/ca/solicitudes/`. Sustituir usuario e IP por los comprobados antes de ejecutar. No copiar el directorio completo.

## 5. Revisar y firmar en A

```bash
cd ~/ca_root-pki/ca
openssl req -in solicitudes/servidor.csr -text -noout -verify
```

Revisar manualmente que la solicitud pertenece al servidor del laboratorio y pide el nombre acordado. Copiar a esta carpeta el archivo público `pki/servidor.ext` del proyecto. Su contenido es:

```ini
basicConstraints=critical,CA:FALSE
keyUsage=critical,digitalSignature,keyEncipherment
extendedKeyUsage=serverAuth
subjectAltName=DNS:videoclub.rewind.test
subjectKeyIdentifier=hash
authorityKeyIdentifier=keyid,issuer
```

`CA:FALSE` indica que este certificado no puede actuar como CA en una cadena válida. `subjectKeyIdentifier` identifica su clave pública y `authorityKeyIdentifier` ayuda a identificar la clave de la CA emisora. `serverAuth` indica su uso para autenticar un servidor TLS. El SAN fija el nombre autorizado por la CA, después de comprobar la solicitud.

```bash
openssl x509 -req -in solicitudes/servidor.csr \
  -CA ca.crt -CAkey private/ca.key -CAcreateserial \
  -out emitidos/servidor.crt -days 365 -sha256 -extfile servidor.ext
openssl x509 -in emitidos/servidor.crt -text -noout
```

La contraseña solicitada es la de la clave de la CA. Conservar también el archivo de número de serie que crea OpenSSL. Revisar Subject, Issuer, fechas, SAN, CA:FALSE y uso de servidor TLS.

Devolver únicamente `emitidos/servidor.crt` y `ca.crt` a B. Recibirlos en `~/mf0489/`. No crear `/etc/certificados`: el enunciado actualizado utiliza la carpeta personal y luego las rutas definitivas de `/etc/ssl/`.

## 6. Ubicaciones finales en B

Con los tres archivos ya en `~/mf0489/`, ejecutar desde la cuenta habitual con sudo:

```bash
sudo install -d -m 755 /etc/ssl/mf0489
sudo install -o root -g root -m 600 ~/mf0489/servidor.key /etc/ssl/private/servidor.key
sudo install -o root -g root -m 644 ~/mf0489/servidor.crt /etc/ssl/certs/servidor.crt
sudo install -o root -g root -m 644 ~/mf0489/ca.crt /etc/ssl/mf0489/ca.crt
sudo stat -c '%U:%G %a %n' /etc/ssl/private/servidor.key /etc/ssl/certs/servidor.crt /etc/ssl/mf0489/ca.crt
```

Esto prepara los archivos; todavía no instala ni configura Nginx. La copia inicial de la clave también debe permanecer restringida. No mostrar el contenido de ninguna clave privada.

## 7. Verificaciones reales que habrá que conservar

Antes de indicar nuestra CA, verificar sin añadirla al almacén de confianza:

```bash
openssl verify -purpose sslserver -verify_hostname videoclub.rewind.test /etc/ssl/certs/servidor.crt
```

Se espera un fallo si la CA todavía no es de confianza. Registrar el error real: no implica necesariamente una firma incorrecta. Si ya está instalada, documentar esa circunstancia. Después comprobar cadena, finalidad de servidor y nombre correcto:

```bash
openssl verify -CAfile /etc/ssl/mf0489/ca.crt -purpose sslserver \
  -verify_hostname videoclub.rewind.test /etc/ssl/certs/servidor.crt
```

Nombre incorrecto (debe fallar; es una prueba deliberada):

```bash
openssl verify -CAfile /etc/ssl/mf0489/ca.crt -purpose sslserver \
  -verify_hostname servidor-equivocado.test /etc/ssl/certs/servidor.crt
```

Vigencia y datos del certificado:

```bash
openssl x509 -in /etc/ssl/certs/servidor.crt -noout -subject -issuer -dates -ext subjectAltName
openssl x509 -in /etc/ssl/certs/servidor.crt -noout -checkend 0
```

`-checkend 0` comprueba la caducidad. La verificación completa de la cadena también debe aceptar el inicio de validez y el resto de condiciones.

Comparación de las claves públicas (los dos SHA256 deben coincidir):

```bash
sudo openssl pkey -in /etc/ssl/private/servidor.key -pubout -outform DER | openssl dgst -sha256
openssl x509 -in /etc/ssl/certs/servidor.crt -pubkey -noout | openssl pkey -pubin -outform DER | openssl dgst -sha256
```

Estos comandos extraen únicamente la parte pública. Un hash coincidente confirma que certificado y clave corresponden entre sí; no sustituye la verificación de confianza ni de nombre.

## Tabla obligatoria de comprobaciones

| Comprobación | Resultado real | Interpretación |
|---|---|---|
| La CA raíz se verifica con su propio certificado | ca.crt: OK | Raíz válida respecto a la confianza indicada expresamente |
| Verificación sin confiar en la CA | Error 20: unable to get local issuer certificate | La CA no está en la confianza predeterminada del servidor |
| Certificado verificado con -CAfile | /etc/ssl/certs/servidor.crt: OK | Cadena, finalidad sslserver y nombre correcto verificados |
| SAN coincide con el DNS elegido | DNS:videoclub.rewind.test | Identidad esperada presente |
| Verificación con DNS incorrecto | Error 62: hostname mismatch | Rechazo correcto de servidor-equivocado.test |
| Certificado vigente | 19/10/2026 08:43:04 GMT → 19/10/2027 08:43:04 GMT; checkend correcto | Dentro de vigencia durante la comprobación |
| Clave privada y certificado corresponden | Ambos SHA256: af41f31428245ade8cda156dbe5695c2119ba1a512fb095982ff35c305a5df60 | La clave pública coincide |

Las [evidencias reales de fase 2](evidencias/fase2/README.md) contienen la generación, emisión y comprobaciones. Los fallos de confianza y nombre son pruebas negativas previstas, no averías. La clave instalada tiene propietario root:root y permiso 600; los certificados instalados, 644. Se retiró la copia temporal de la clave tras comparar las claves públicas.

## Conservar la CSR y retirar la copia temporal de la clave

Solo después de comprobar la clave instalada, sus permisos y la coincidencia con el certificado, retirar la copia temporal:

```bash
rm ~/mf0489/servidor.key
```

Conservar `servidor.csr` como evidencia. Nginx usará los archivos de `/etc/ssl/`. En esta ejecución la copia temporal se retiró después de las verificaciones.

## Cómo explicarlo

Primero creo una CA fuera del servidor. Después el servidor genera su clave y una solicitud que contiene su clave pública y su nombre. La CA comprueba esa solicitud y firma el certificado. Devuelvo al servidor los certificados públicos y verifico firma, nombre, fechas y coincidencia con su clave. HTTPS se configurará posteriormente con estos archivos.

Los certificados públicos, la CSR y las extensiones pueden documentarse en el repositorio cuando existan y se hayan revisado. Las claves privadas, sus contraseñas, archivos .env y paquetes de claves permanecen fuera de GitHub.

Consulta de opciones: [generación de claves](https://docs.openssl.org/3.0/man1/openssl-genpkey/), [solicitudes y certificados raíz](https://docs.openssl.org/3.0/man1/openssl-req/) y [verificación](https://docs.openssl.org/3.0/man1/openssl-verification-options/).

## Ejecución y transferencia de archivos

Se utilizó VMware Tools para ejecutar las comprobaciones en cada VM y copiar únicamente CSR y certificados públicos, con Windows como intermediario. Los archivos privados permanecieron en su entorno. La guía muestra también SCP como alternativa manual de transferencia. La contraseña de la CA se proporcionó mediante un archivo temporal restringido, retirado tras la emisión; para repetir manualmente, los comandos de la guía permiten introducirla de forma interactiva.
