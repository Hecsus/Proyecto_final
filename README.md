# REWIND 1999 — Proyecto PF88

Primera entrega del proyecto integrado de ciberseguridad del módulo **MF0488_3**. La línea base se realizó el **16 de septiembre de 2026** y se amplió y verificó el **17 de septiembre de 2026** dentro de una red NAT privada de VMware.

## Identificación

| Dato | Valor |
|---|---|
| Nombre del proyecto | REWIND 1999 |
| Alumno | Daniel León Martínez |
| Modalidad | Individual |
| Temática | Videoclub y archivo cinematográfico ficticio de los años 90 |

## Descripción del sistema

REWIND 1999 representa el servidor de un pequeño videoclub ficticio. Su servicio principal es un catálogo creado con WordPress, la aplicación utilizada en clase. WordPress se ejecuta en un contenedor Docker y guarda sus datos en MariaDB, situada en otro contenedor. Ubuntu Server es el sistema anfitrión y se administra mediante SSH. Suricata se instala directamente en Ubuntu para observar el tráfico de la interfaz de red y generar eventos y alertas. Los datos son inventados y todas las pruebas se limitan a la red NAT del laboratorio.

## Tecnologías

- VMware Workstation.
- Ubuntu Server 22.04 LTS.
- OpenSSH.
- Docker Engine y Docker Compose.
- WordPress con Apache.
- MariaDB.
- Suricata.
- Git y GitHub.

## Arquitectura inicial

```text
                 Windows o Kali del laboratorio
                            |
                +-----------+-----------+
                |                       |
             SSH 22                 HTTP 8080
                |                       |
                v                       v
        +--------------- UBUNTU SERVER ---------------+
        | OpenSSH                       Suricata       |
        |                                  |           |
        |                                  +--> logs   |
        |                                              |
        | Docker                                       |
        |   WordPress + Apache                         |
        |        |  red_backend                        |
        |        v                                     |
        |     MariaDB --> volumen persistente          |
        +----------------------------------------------+
```

Suricata observa `ens192`, la interfaz NAT de Ubuntu. MariaDB se comunica con WordPress por la red interna `rewind_backend` y no publica el puerto 3306 en el host.

## Fase 1 — Diseño inicial

### Componentes previstos y desplegados

| Componente | Tecnología | Función |
|---|---|---|
| Servidor | Ubuntu Server 22.04 | Sistema principal |
| Administración | OpenSSH | Acceso remoto y registros de autenticación |
| Contenedores | Docker y Docker Compose | Ejecución reproducible de servicios |
| Aplicación | WordPress con Apache | Catálogo web del videoclub |
| Base de datos | MariaDB | Persistencia de WordPress |
| IDS | Suricata | Monitorización y generación de alertas |

![Sistema y recursos comprobados](docs/evidencias/PF88/capturas/E01.png)

## Fase 2 — Servidor e infraestructura Docker

### Servicios y puertos

| Servicio | Puerto | Expuesto | Función |
|---|---:|---|---|
| OpenSSH | 22/TCP | Sí, en la red NAT del laboratorio | Administración de la VM |
| WordPress | 8080/TCP | Sí, en la red NAT del laboratorio | Acceso a la aplicación web |
| MariaDB | 3306/TCP | No | Uso interno entre WordPress y MariaDB |
| Suricata | No publica puerto | No | Observación del tráfico de `ens192` |

WordPress pertenece a `rewind_frontend` y `rewind_backend`. MariaDB solo pertenece a `rewind_backend`. Los datos se guardan en `rewind_wordpress_data` y `rewind_db_data`, por lo que no desaparecen al recrear los contenedores.

![WordPress y MariaDB en ejecución](docs/evidencias/PF88/capturas/E04.png)

La explicación completa se encuentra en [Servidor e infraestructura Docker](docs/SERVIDOR_E_INFRAESTRUCTURA_DOCKER.md).

## Fase 3 — Preparación de registros

### Mapa de evidencias

| Acción | Dónde buscar |
|---|---|
| Inicio, parada o error de un servicio Linux | `journalctl` y `journalctl -u SERVICIO` |
| Login SSH correcto o incorrecto | `journalctl -u ssh` |
| Petición web correcta o 404 | `docker logs rewind-wordpress` |
| Arranque y errores de MariaDB | `docker logs rewind-db` |
| Estado y salida de los contenedores | `docker compose ps` y `docker compose logs` |
| Alerta de Suricata | `/var/log/suricata/fast.log` |
| Evento estructurado de Suricata | `/var/log/suricata/eve.json` |

La zona horaria es `Europe/Madrid`, NTP está activo y los eventos se validaron con fecha 16 de septiembre de 2026. La captura E06 contiene un acceso aceptado y otro rechazado; E07 contiene una petición 200 y otra 404.

## Fase 4 — Implantación de Suricata

Suricata está instalado en Ubuntu, habilitado al arrancar, asociado a `ens192` y configurado con `HOME_NET: "[192.168.133.133/32]"` durante las pruebas.

```text
alert icmp any any -> $HOME_NET any (msg:"PF88 - Ping detectado"; itype:8; sid:1000001; rev:1;)
```

| Parte | Explicación |
|---|---|
| `alert` | Genera una alerta cuando coincide la regla |
| `icmp` | Protocolo utilizado por ping |
| `any any` | Cualquier dirección y puerto de origen |
| `->` | Dirección del tráfico hacia el destino |
| `$HOME_NET` | Dirección protegida por el IDS |
| `any` | Cualquier puerto de destino; ICMP no utiliza puertos TCP/UDP |
| `msg` | Texto que aparece en el registro |
| `itype:8` | Solicitud ICMP Echo Request |
| `sid:1000001` | Identificador único de la regla local |
| `rev:1` | Primera revisión de la regla |

La configuración se validó con `sudo suricata -T -c /etc/suricata/suricata.yaml`. Cuatro pings controlados desde Windows generaron cuatro alertas reales.

![Alerta ICMP real](docs/evidencias/PF88/capturas/E09.png)

## Fase 5 — Pruebas de detección y línea base

| Acción | Fuente | Detectada/registrada | Información obtenida |
|---|---|---|---|
| SSH correcto | Journal de SSH | Registrada | Hora, IP `192.168.133.1`, usuario `rewind` y acceso aceptado |
| SSH incorrecto | Journal de SSH | Registrada | Hora, IP, usuario y autenticación fallida |
| Web válida | Log de Apache en Docker | Registrada | IP, hora, método GET, ruta `/` y código 200 |
| Web 404 | Log de Apache en Docker | Registrada | IP, hora, método GET, ruta `/no-existe-pf88` y código 404 |
| Docker | Docker events y logs | Registrada | E14 conserva parada, arranque y reinicio del contenedor; respuesta final HTTP 200 |
| Ping | `fast.log` y `eve.json` | Detectada y registrada | IP origen/destino, hora, mensaje y SID 1000001 |
| Nmap | Nmap y Suricata EVE | Registrada | 22 y 8080 abiertos; E15 acota 1000 flujos a la IP y hora del escaneo, sin alerta específica |

![Nmap autorizado desde Kali](docs/evidencias/PF88/capturas/E10.png)

Un **evento** es una actividad que queda registrada. Una **alerta** aparece cuando el tráfico coincide con una regla. Un **incidente** requiere contexto, análisis e impacto. El ping utilizado genera una alerta, pero no constituye por sí solo un incidente.

## Correlación comprobada el 17 de septiembre

| Fuente | Hora original | IP origen | Acción y resultado |
|---|---|---|---|
| Apache | 16/09/2026 22:49:40 UTC | 192.168.133.1 | GET /pf88-correlacion-20260917-004939; HTTP 404 |
| Suricata HTTP | 17/09/2026 00:49:40.640653 CEST | 192.168.133.1 | Misma ruta; destino 192.168.133.133:8080; HTTP 404 |

Las dos horas representan el mismo instante al convertir UTC a CEST. Coinciden origen, ruta y resultado: ambas fuentes registraron la petición de prueba realizada desde Windows. Es una respuesta 404 deliberada del laboratorio, no un incidente confirmado.

## Reconocimiento y límites de la evidencia

El Nmap del 16/09 se ejecutó desde Kali 192.168.133.129 a Ubuntu 192.168.133.133 y encontró 22 y 8080 abiertos. La revisión E15 selecciona flujos cuyo inicio está entre 10:23:01 y 10:23:03 CEST (fin excluido), por la precisión de segundos del informe de Nmap. EVE conserva 1000 eventos flow hacia 1000 puertos, compatibles con esa ejecución. No aparecen eventos DNS ni alertas en esa selección. Los 12 DNS y 2012 flujos de E10 eran totales históricos y no se atribuyen al escaneo.

El journal SSH no muestra entradas en ese intervalo. El log web completo de ese momento no se conserva tras la recreación del 16; por ello no se concluye que no existieran eventos web. Ahora se exportan los logs antes de recrear contenedores.

## Administración y conservación de registros

El 17/09 se comprobaron `PermitRootLogin no`, Docker con `sudo` y límites `max-size: "10m"` y `max-file: "3"` en ambos contenedores. Las copias privadas de logs se verificaron con SHA256. Los volúmenes conservan los datos de WordPress y MariaDB; los logs de contenedores eliminados requieren una exportación previa. Suricata dispone de logrotate y el journal conserva varios arranques.

El reinicio controlado de WordPress registró kill, stop, die, start y restart entre 00:48:47 y 00:48:49 CEST. El evento kill corresponde a la parada solicitada por Docker; no demuestra un ataque. La web volvió a devolver HTTP 200. Un HTTP 500 transitorio del arranque del 16 dio paso a HTTP 200; se añadió una espera explícita de disponibilidad de MariaDB antes de crear WordPress.

![Correlación HTTP](docs/evidencias/PF88/capturas/E13.png)

## Resultados comprobados

- VM: `192.168.133.133/24`, interfaz `ens192`, red NAT.
- Web: `http://192.168.133.133:8080`, código 200; recurso inexistente, código 404.
- Nmap desde Kali `192.168.133.129`: puertos 22 y 8080 abiertos y 998 cerrados.
- Suricata: servicio activo, configuración válida y alertas reales de ICMP.
- Persistencia: WordPress conservó el usuario y el nombre `REWIND 1999` después de recrear los contenedores.
- Consola: idioma y mapa de teclado españoles comprobados después de reiniciar.

## Documentación y evidencias

- [Guía paso a paso](docs/GUIA_PASO_A_PASO.md).
- [Explicación del proyecto](docs/EXPLICACION_DEL_PROYECTO.md).
- [Servidor e infraestructura Docker](docs/SERVIDOR_E_INFRAESTRUCTURA_DOCKER.md).
- [Monitorización y línea base](docs/MONITORIZACION_Y_LINEA_BASE.md).
- [Resultados reales](docs/RESULTADOS_REALES.md).
- [Índice visual de evidencias](docs/EVIDENCIAS_PF88.md).
- [Informe de entrega en Markdown](entrega/PF88_REWIND_1999.md).
- [Informe de entrega en PDF](entrega/PF88_REWIND_1999.pdf).

## Estructura del repositorio

```text
Proyecto_final/
├── README.md
├── .gitignore
├── .env.example
├── docker-compose.yml
├── docker/
├── config/
├── scripts/
├── suricata/
├── docs/
└── entrega/
```

`docker/` y `config/` explican qué elementos se gestionan sin duplicar configuraciones. Las contraseñas, `.env`, la VM, los discos, los registros completos y los archivos privados quedan excluidos mediante `.gitignore`.

## Estado de PF88

- [x] Proyecto, descripción, arquitectura y componentes documentados.
- [x] Ubuntu, SSH, Docker Compose, WordPress y MariaDB operativos.
- [x] Comunicación web–base de datos, redes y persistencia comprobadas.
- [x] Fuentes de evidencia identificadas y eventos reales localizados.
- [x] Suricata activo, interfaz y HOME_NET correctos, regla propia validada.
- [x] Ping, Nmap, línea base y correlación básica completados.
- [x] Evidencias, informe y documentación publicados sin secretos.
