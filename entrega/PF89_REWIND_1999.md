# REWIND 1999 — PF89

## Identificación

| Dato | Valor |
|---|---|
| Alumno | Daniel León Martínez |
| Modalidad | Individual |
| Módulo | MF0489_3 — Sistemas seguros de acceso y transmisión de datos |
| Proyecto | Videoclub ficticio REWIND 1999 |


## Objetivo y punto de partida

Se amplía la infraestructura de PF88 para ofrecer WordPress mediante HTTPS con una CA propia y Nginx. Se conservan Ubuntu, SSH, Docker, WordPress, MariaDB, volúmenes y Suricata. La primera entrega permanece separada como referencia.

| Equipo | Función | Dirección comprobada |
|---|---|---|
| REWIND-PF89, Ubuntu 22.04.5 | Servidor del videoclub, Docker, SSH e IDS | 192.168.133.133; ens192; NAT |
| Kali | CA externa y cliente de pruebas | 192.168.133.129; eth0; NAT |

El nombre interno de Ubuntu sigue siendo rewind-pf88, heredado de PF88; se distingue la copia por su VM y directorio. Al arrancar la copia, Netplan buscaba la MAC de la máquina anterior. Se guardó la configuración y se ajustó a la MAC actual de ens192, manteniendo NAT. Después se comprobó conectividad y arranque.

## Fase 1 — Arquitectura

![Arquitectura de PF89](../docs/mf0489/arquitectura-pf89.svg)

Nginx es la entrada HTTPS y termina TLS. El tramo Nginx–WordPress utiliza HTTP interno; WordPress se comunica con MariaDB por la red backend. La CA está fuera de REWIND y no participa en cada visita: emite el certificado previamente. Suricata observa la interfaz de entrada; los logs web completan lo que el IDS no puede leer dentro de HTTPS.


| Origen | Destino | Protocolo y puerto | Dónde circula | Función |
|---|---|---|---|---|
| Cliente del laboratorio | Nginx | HTTPS, TCP 443 | Red NAT del laboratorio | Acceso cifrado a WordPress |
| Nginx | WordPress/Apache | HTTP, TCP 80 | `rewind_frontend` | Enviar la petición después de terminar TLS |
| WordPress | MariaDB | Protocolo MariaDB, TCP 3306 | `rewind_backend` | Guardar y consultar datos |
| Administrador | Ubuntu | SSH, TCP 22 | Red NAT del laboratorio | Administración del servidor |
| Ubuntu y administrador de la CA | Entorno contrario | Transferencia controlada de archivos por SSH | Red del laboratorio | Enviar CSR y devolver certificados públicos |

| Red Docker | Componentes previstos |
|---|---|
| `rewind_frontend` | Nginx y WordPress |
| `rewind_backend` | WordPress y MariaDB |

## Fase 2 — PKI con OpenSSL

En Kali se creó una CA con RSA4096, clave cifrada AES256 y permiso600. Su raíz autofirmada usa SHA256, CA:TRUE, pathlen:0 y usos keyCertSign/cRLSign. En REWIND se generó una clave RSA3072 sin contraseña para el arranque automático de Nginx y una CSR con CN/SAN videoclub.rewind.test. Se revisó la solicitud y se firmó un certificado de servidor con CA:FALSE y serverAuth.

Se transfirieron únicamente CSR y certificados públicos mediante VMware Tools, usando Windows como intermediario. La clave privada de la CA permanece en Kali; la del servidor permanece en REWIND. Se verificó la correspondencia antes de retirar la copia temporal de la clave del servidor.

| Archivo instalado en REWIND | Propietario | Permiso |
|---|---|---|
| /etc/ssl/private/servidor.key | root:root | 600 |
| /etc/ssl/certs/servidor.crt | root:root | 644 |
| /etc/ssl/mf0489/ca.crt | root:root | 644 |


| Comprobación | Resultado real | Interpretación |
|---|---|---|
| La CA raíz se verifica con su propio certificado | ca.crt: OK | Raíz válida respecto a la confianza indicada expresamente |
| Verificación sin confiar en la CA | Error 20: unable to get local issuer certificate | La CA no está en la confianza predeterminada del servidor |
| Certificado verificado con -CAfile | /etc/ssl/certs/servidor.crt: OK | Cadena, finalidad sslserver y nombre correcto verificados |
| SAN coincide con el DNS elegido | DNS:videoclub.rewind.test | Identidad esperada presente |
| Verificación con DNS incorrecto | Error 62: hostname mismatch | Rechazo correcto de servidor-equivocado.test |
| Certificado vigente | 19/10/2026 08:43:04 GMT → 19/10/2027 08:43:04 GMT; checkend correcto | Dentro de vigencia durante la comprobación |
| Clave privada y certificado corresponden | Ambos SHA256: af41f31428245ade8cda156dbe5695c2119ba1a512fb095982ff35c305a5df60 | La clave pública coincide |

## Fase 3 — HTTPS con Nginx y Docker

Se añadió Nginx1.30.6 al Compose existente. Configuración, certificado y clave del servidor se montan solo en lectura. Se conserva WordPress con Apache, su conexión con MariaDB y los volúmenes rewind_wordpress_data y rewind_db_data. Nginx utiliza wordpress:80 como backend y transmite Host, IP y protocolo original.


| Servicio | Antes, publicación al host | Después, publicación prevista | Red Docker |
|---|---|---|---|
| Nginx `reverse-proxy` | No existe | 80 HTTP de redirección y 443 HTTPS | `net_frontend`, nombre real `rewind_frontend` |
| `wordpress` | 8080 hacia su 80 | Ninguna; acceso interno desde Nginx | `net_frontend` y `net_backend` |
| `db` | Ninguna | Ninguna | `net_backend`, nombre real `rewind_backend` |
| SSH del host | 22 | 22 | NAT del laboratorio |

Antes del cambio se respaldaron Compose, .env, SQL y archivos WordPress y se comprobaron sus hashes. Las URL home/siteurl se actualizaron de forma controlada a https://videoclub.rewind.test. Se revisó la sintaxis con docker compose config --quiet y nginx -t.

Las pruebas se hicieron desde Kali con --resolve y --cacert, sin ignorar la confianza. HTTP devuelve301 y conserva ruta y parámetros. La portada y el login responden200. La consulta de datos WordPress funciona mediante ?rest_route=/wp/v2/posts; /wp-json/wp/v2/posts devolvió404 por la configuración de enlaces existente, sin impedir HTTPS.


| Prueba | Resultado real | Evidencia |
|---|---|---|
| Sintaxis Compose y Nginx | Correctas | Configuración validada y nginx -t satisfactorio |
| Publicaciones y redes correctas | Nginx 80/443; WordPress y DB internos | docker compose ps e inspección de montajes/volúmenes |
| HTTP redirige a HTTPS conservando ruta | 301; mantiene /prueba-ruta?origen=pf89 | Prueba desde Kali |
| HTTPS confiable con nombre correcto | Verification OK; portada HTTP 200 | curl con CA y OpenSSL desde Kali |
| Portada, enlaces y login de WordPress | Portada y login 200; enlaces conservados a nombre HTTPS | Pruebas cliente y contenido consultado |
| Acceso al catálogo y datos anteriores conservados | Página Videoclub REWIND 1999 y datos persistentes accesibles | Página WordPress y consulta REST con ?rest_route= |

## Fase 4 — Auditoría TLS y monitorización

Se comprobó el certificado presentado por el servicio real, su identidad, confianza y negociación. La configuración activa permite TLS1.2 y TLS1.3. El intento TLS1.1 recibió una alerta protocol version70; se contrastó con nginx -T.


| Prueba | Resultado real | Evidencia |
|---|---|---|
| Contenedores y reverse proxy activos | Correcto | Compose y nginx -t |
| Puerto 443 accesible desde el cliente | Correcto desde Kali .129 | Conexión a REWIND .133 |
| Certificado y dominio válidos | SAN videoclub.rewind.test verificado | curl/OpenSSL |
| Verificación de confianza satisfactoria | Verification: OK | OpenSSL con CA |
| Versión TLS negociada | TLS 1.2 y TLS 1.3 en pruebas forzadas | OpenSSL |
| Cipher suite negociada | ECDHE-RSA-AES256-GCM-SHA384 / TLS_AES_256_GCM_SHA384 | OpenSSL |
| Aplicación funcionando | Portada y login 200; datos WordPress consultados | curl desde Kali |

| Protocolo | Resultado real | ¿Cumple el requisito? |
|---|---|---|
| TLS 1.1 | Rechazado con alerta protocol version 70 | Sí; configuración activa solo TLS1.2/1.3 |
| TLS 1.2 | Negociación y confianza OK | Sí |
| TLS 1.3 | Negociación y confianza OK | Sí |

### Visibilidad HTTP y HTTPS

Una captura limitada en ens192 entre Kali y REWIND, puertos80/443, recogió75 paquetes y cero descartes del kernel. Se observó GET y la redirección HTTP. La ruta HTTPS no apareció como texto HTTP claro en la interfaz externa; esta observación se relaciona con TLS verificado, no se presenta como prueba suficiente por sí sola.


| Elemento observado desde la interfaz externa | HTTP | HTTPS |
|---|---|---|
| IP origen y destino | Visibles en ambos sentidos | Visibles en ambos sentidos |
| Puerto de conexión | Visible | Visible |
| Método HTTP (GET, HEAD...) | GET visible | No visible como texto HTTP |
| Ruta solicitada (/mf0489-prueba-...) | Visible en petición y redirección | No visible en texto claro |
| Versión TLS / metadatos TLS | No procede para HTTP | Datos TLS; validar versión mediante cliente y logs |
| Contenido HTTP en texto claro | Visible en petición/redirección | No observado en la captura externa |
| Eventos disponibles en Suricata | Según flujo HTTP del ensayo | Alertas SID1000002; EVE TLS observado en algunas negociaciones |

Suricata mostró campos del certificado en TLS1.2. No se presupone esa visibilidad en TLS1.3. Un evento del intento TLS1.1 no demuestra una sesión aceptada. Nginx, después de terminar TLS, sí registra método, ruta, estado, versión y cipher suite.

### Regla propia y correlación

Se conservó la regla ICMP de PF88. La regla nueva genera una alerta de laboratorio por SYN hacia443. Un aviso inicial de dirección se resolvió añadiendo flow:to_server e incrementando la revisión. La configuración se validó y el servicio continuó activo.

```text
alert tcp any any -> $HOME_NET 443 (msg:"MF0489 - Conexion HTTPS observada"; flags:S; flow:to_server; sid:1000002; rev:2;)
```


| Campo | Suricata | Nginx |
|---|---|---|
| Fecha y hora | 19/10/2026 10:48:49.356249 +0200 | 19/10/2026 08:48:49 +0000 |
| Dirección IP del cliente, si es visible | 192.168.133.129:51926 | 192.168.133.129:51926 |
| Dirección/puerto de destino | 192.168.133.133:443 | Entrada publicada 192.168.133.133:443 hacia Nginx |
| Acción o evento | SYN; SID1000002 rev2 | GET /mf0489-correlacion-02 |
| Resultado | Alerta de laboratorio | HTTP404 |
| Información TLS / HTTP observable | Conexión; no lectura de la URL cifrada | TLSv1.3 y TLS_AES_256_GCM_SHA384; ruta y estado HTTP |

Las dos horas equivalen al normalizar la zona. La IP y puerto de origen coinciden en este ensayo. La ruta inexistente devuelve404, resultado esperado que no invalida la prueba HTTPS. Suricata observa la conexión, no la ruta cifrada. Se trata de un evento y una alerta de comprobación autorizada, sin evidencia de incidente.


| Comprobación | Resultado real | Evidencia |
|---|---|---|
| HTTP redirige y HTTPS verifica sin -k | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| DNS coincide con SAN | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| TLS 1.2/1.3 y exclusión de TLS 1.1 en configuración activa | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| WordPress, MariaDB y datos conservados | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| Solo puertos necesarios publicados | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| Clave 600 y montajes Nginx de solo lectura | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| CA privada externa y secretos excluidos de GitHub | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| Suricata activo y alerta propia conservada | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |

## Fase 5 — Recuperación, reproducción y continuidad

El respaldo SQL se importó en una base temporal sin sustituir la activa:12 tablas recuperadas frente a12 activas,5 registros wp_posts y opciones anteriores consultables. La base temporal se retiró tras la prueba. El archivo WordPress se generó y se verificó su hash; no se reemplazó la instalación activa con él.

Se recrearon WordPress y Nginx con el Compose y los volúmenes conservados; HTTPS siguió respondiendo200. Se reinició REWIND y se comprobaron SSH, Docker y Suricata activos, los contenedores disponibles, nginx -t correcto y HTTPS200. El punto VMware PF89-base-antes-PKI se creó y aparece en el inventario de snapshots. No se ha probado una restauración completa de la VM desde cero.

| Comprobación | Resultado |
|---|---|
| Diagrama y configuración coherentes | Actualizados en los documentos de cada fase |
| PKI, identidad y confianza | Pruebas positivas y negativas conservadas |
| HTTP a HTTPS y aplicación | Redirección301; portada/login200 y datos WordPress accesibles |
| Claves y montajes | CA externa; clave servidor600; montajes Nginx solo lectura |
| Recuperación SQL controlada | Importación y consulta correctas en base temporal |
| Recreación con volúmenes | Datos conservados y HTTPS200 |
| Arranque limpio | Red y servicios activos; HTTPS200 |
| Documentación y evidencias | Guías, tablas y salidas reales conservadas |
| Publicación de estos cambios | Documentación, configuraciones y evidencias en la rama pf89-preparacion; secretos y VM excluidos |

## Evidencias y reproducción

Las salidas se conservan en docs/mf0489/evidencias/fase2, fase3, fase4 y fase5. Las guías completas están en docs/mf0489 y el despliegue real de Ubuntu en /home/rewind/Proyecto_final. El README funciona como índice. No ejecutar generadores sobre las claves existentes: una reproducción desde cero necesita claves propias y el procedimiento documentado.

La revisión de confianza y resolución en Windows no se ha realizado por elección del autor; las pruebas del servicio se han validado desde Kali. Las credenciales y los materiales personales de estudio se guardan en privado y no forman parte de esta entrega.
