# 🔐 Scripts de PF89

Estos scripts reúnen los comandos de las guías para repetir la PKI y las comprobaciones. No sustituyen la explicación ni las evidencias originales.

🧪 [Resultados de las pruebas de los scripts](../../docs/mf0489/evidencias/scripts/README.md): ensayo de generación aislado en Ubuntu y comprobación HTTPS desde Kali, con su alcance y limitaciones.

**El laboratorio actual ya tiene claves y certificados. No repitas los generadores sobre él.** Utiliza una copia nueva para practicar. Los generadores rechazan los archivos de salida existentes. Los scripts no instalan certificados ni cambian WordPress, SSH o Suricata automáticamente.

## 🧭 Qué ejecutar y dónde

| Orden | Script | Equipo | Resultado |
|---|---|---|---|
| 1 | [07_crear_ca.sh](07_crear_ca.sh) | Kali, cuenta habitual sin sudo | CA RSA 4096, clave cifrada y certificado raíz |
| 2 | [08_crear_csr.sh](08_crear_csr.sh) | REWIND, cuenta habitual sin sudo | Clave RSA 3072 y solicitud para videoclub.rewind.test |
| 3 | [09_firmar_certificado.sh](09_firmar_certificado.sh) | Kali, cuenta habitual sin sudo | Certificado firmado después de revisar y confirmar la CSR |
| 4 | [10_verificar_pki.sh](10_verificar_pki.sh) | REWIND | Confianza, nombre, fechas y correspondencia de claves públicas |
| 5 | [11_comprobar_https.sh](11_comprobar_https.sh) | Kali | HTTP, HTTPS y conexiones TLS 1.2/1.3 contra REWIND |

La contraseña de la CA la solicita OpenSSL. No se incluye en los scripts, no se pasa como argumento ni se guarda en un archivo temporal. La contraseña de sudo, si hace falta para leer la clave instalada del servidor, es la de la cuenta de REWIND.

## ▶️ Pasos para una reproducción nueva

Desde la raíz de una copia del repositorio en Kali:

```bash
bash scripts/pf89/07_crear_ca.sh
```

Crea la CA en `~/ca_root-pki/ca`. OpenSSL pide crear y confirmar su contraseña, y volver a introducirla al firmar el certificado raíz.

Desde la raíz de otra copia del repositorio en REWIND:

```bash
bash scripts/pf89/08_crear_csr.sh
```

Crea `~/mf0489/servidor.key` y `servidor.csr`. Transfiere **solo la CSR** a `~/ca_root-pki/ca/solicitudes/servidor.csr` de Kali, usando el procedimiento de la [fase 2](../../docs/mf0489/fase2-pki.md#4-crear-la-clave-y-la-csr-en-b). No copies la clave privada.

En Kali, con la CSR recibida:

```bash
bash scripts/pf89/09_firmar_certificado.sh
```

Lee los datos de la solicitud antes de responder `s`. El script utiliza las extensiones públicas de [servidor.ext](../../pki/servidor.ext) y pide la contraseña de la CA para firmar. Conserva el número de serie de la CA. Devuelve únicamente `ca.crt` y `emitidos/servidor.crt` a REWIND.

Instala los archivos mediante los comandos explicados en la [fase 2, ubicaciones finales](../../docs/mf0489/fase2-pki.md#6-ubicaciones-finales-en-b). Después verifica:

```bash
bash scripts/pf89/10_verificar_pki.sh
```

Sin argumentos usa los certificados y la clave instalados en `/etc/ssl/`. La prueba con nombre incorrecto debe fallar. El fallo sin indicar la CA también es esperado si no está incorporada al almacén de confianza. El script no muestra el contenido de la clave privada: compara las claves públicas derivadas.

Con HTTPS desplegado según la [fase 3](../../docs/mf0489/fase3-https-docker.md), espera a que los contenedores estén listos después de arrancar la VM. Desde Kali:

```bash
bash scripts/pf89/11_comprobar_https.sh IP_COMPROBADA_DE_REWIND
```

Sustituye el marcador por la IP real del laboratorio. El segundo argumento permite indicar otra ruta al certificado público de la CA. No usa `curl -k`, no instala confianza en Windows y no requiere modificar DNS. La [fase 4](../../docs/mf0489/fase4-auditoria-tls-monitorizacion.md) conserva las pruebas de rechazo TLS 1.1, captura y correlación de registros; el script 11 no las sustituye.

## 📖 Cómo leer un script

| Elemento | Significado |
|---|---|
| `#!/usr/bin/env bash` | Indica que el archivo utiliza Bash |
| `set -euo pipefail` | Hace fallar el script ante errores no gestionados, variables sin definir o fallos de una tubería |
| `"${1:-ruta}"` | Utiliza el primer argumento, o la ruta indicada si no se proporciona |
| `umask 077` | Restringe los permisos iniciales de los archivos nuevos |
| `if ...; then ...; fi` | Comprueba una condición antes de continuar |
| `read -r` | Lee una respuesta del usuario sin interpretar barras invertidas |
| `exit 1` | Termina indicando un error o una cancelación |

Para estudiar la sintaxis sin ejecutar las acciones:

```bash
bash -n scripts/pf89/07_crear_ca.sh
```

Los scripts 07 y 08 aceptan un directorio alternativo como primer argumento, y el 09 acepta la carpeta de CA. El 10 admite rutas de CA, certificado y clave, en ese orden. Esto permite realizar ensayos aislados. No cambies rutas a ciegas ni mezcles los archivos del ensayo con las claves del laboratorio existente.
