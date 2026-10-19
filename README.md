# REWIND 1999 — Preparación PF89

Esta rama prepara las cinco fases publicadas de MF0489, partiendo de PF88. La entrega y las evidencias de PF88 que aparecen debajo se conservan como antecedentes; no son pruebas de HTTPS ni de la PKI.

Consulta el [índice de PF89](docs/mf0489/README.md), el [diseño de arquitectura](docs/mf0489/fase1-arquitectura.md) y la [guía de PKI](docs/mf0489/fase2-pki.md). El diseño y el procedimiento están preparados; la generación de certificados y las verificaciones siguen pendientes. Las guías de HTTPS, auditoría TLS, monitorización y entrega ya están disponibles en el índice. La configuración de Nginx está preparada; todavía no se ha desplegado.

---
# REWIND 1999 — Proyecto PF88

Primera entrega del proyecto integrado de ciberseguridad del módulo **MF0488_3**. Se preparó una línea base con pruebas reales dentro de una red NAT privada de VMware.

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

| Acción | URL donde buscar (ruta o consulta) |
|---|---|
| Inicio, parada o error de un servicio Linux | `journalctl` y `journalctl -u SERVICIO` |
| Login SSH correcto o incorrecto | `journalctl -u ssh` |
| Petición web correcta o 404 | `sudo docker logs rewind-wordpress` |
| Arranque y errores de MariaDB | `sudo docker logs rewind-db` |
| Estado y salida de los contenedores | `sudo docker compose ps` y `sudo docker compose logs` |
| Alerta de Suricata | `/var/log/suricata/fast.log` |
| Evento estructurado de Suricata | `/var/log/suricata/eve.json` |

La zona horaria es `Europe/Madrid`, NTP está activo y los eventos se validaron durante las pruebas. La captura E06 contiene un acceso aceptado y otro rechazado; E07 contiene una petición 200 y otra 404.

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
| Nmap | Nmap y Suricata EVE | Registrada | 22 y 8080 abiertos; E15 selecciona 1000 flujos por las IP y el intervalo del escaneo, sin alerta específica |

![Nmap autorizado desde Kali](docs/evidencias/PF88/capturas/E10.png)

Un **evento** es una actividad que queda registrada. Una **alerta** aparece cuando el tráfico coincide con una regla. Un **incidente** requiere contexto, análisis e impacto. El ping utilizado genera una alerta, pero no constituye por sí solo un incidente.

## Correlación comprobada

| Fuente | Hora original | IP origen | Acción y resultado |
|---|---|---|---|
| Apache | 16/09/2026 22:49:40 UTC | 192.168.133.1 | GET /pf88-correlacion-20260917-004939; HTTP 404 |
| Suricata HTTP | 17/09/2026 00:49:40.640653 CEST | 192.168.133.1 | Misma ruta; destino 192.168.133.133:8080; HTTP 404 |

Correlacionar significa comparar registros de distintas fuentes para relacionarlos con una misma acción. En esta prueba se pidió desde Windows una página inexistente. Apache y Suricata guardaron la misma IP de origen, ruta y respuesta 404.

Apache usa UTC y Suricata usa CEST en esta captura. CEST lleva dos horas de adelanto; por eso también cambia el día al pasar de un registro al otro. Al convertir ambas horas a la misma zona, coinciden en el mismo segundo. Suricata muestra además fracciones de segundo. Estos datos permiten relacionar los dos registros con la petición de prueba. La respuesta 404 era esperada y no demuestra un incidente.

## Reconocimiento y límites de la evidencia

Se ejecutó Nmap desde Kali `192.168.133.129` contra Ubuntu `192.168.133.133`. El resultado mostró los puertos 22 y 8080 abiertos. En E15 se seleccionaron los registros de Suricata que coinciden con las IP y el intervalo de la prueba. Aparecen 1000 registros de tipo `flow` hacia 1000 puertos. Un flujo es un resumen del tráfico intercambiado entre dos equipos. Estos registros son compatibles con el escaneo.

En esa selección no aparecen eventos DNS ni alertas. La captura E10 muestra también un recuento acumulado de 12 eventos DNS y 2012 flujos; ese recuento incluye actividad anterior y no se puede atribuir entero a Nmap. E15 permite limitar la comparación a la prueba. El enunciado no exige una alerta específica de Nmap, sino explicar qué información queda registrada.

La consulta del registro de SSH no mostró entradas durante el escaneo. El registro web completo de ese momento se perdió al recrear los contenedores y no se puede comprobar toda la actividad web de esa prueba. Esto no permite afirmar que no hubiera actividad. Para evitar esa pérdida, el procedimiento incluye guardar los logs antes de recrear los contenedores.

## Administración y conservación de registros

Se comprobó que `PermitRootLogin no` impide entrar directamente como root por SSH. El usuario del laboratorio administra Docker con `sudo`. En ambos contenedores se configuró un límite de 10 MB por archivo de log y un máximo de tres archivos (`max-size: "10m"` y `max-file: "3"`), para controlar el espacio que ocupan.

Los volúmenes conservan los datos de WordPress y MariaDB, pero no los logs de un contenedor eliminado. Por eso se guardan copias privadas de los registros. Se verificaron con SHA256, una huella que permite comprobar si el archivo ha cambiado. Suricata utiliza `logrotate` para renovar sus archivos de registro y el registro del sistema conserva información de varios arranques.

Al reiniciar WordPress, Docker registró los eventos `kill`, `stop`, `die`, `start` y `restart`. En esta prueba corresponden a la parada y al arranque del contenedor. El nombre `kill` no significa por sí solo que hubiera un ataque. Después, la web volvió a responder con HTTP 200.

Durante un arranque anterior apareció un error HTTP 500 y después la web respondió con HTTP 200. Para mejorar el arranque se añadió al script una espera: primero comprueba que MariaDB está disponible y después inicia WordPress.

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
