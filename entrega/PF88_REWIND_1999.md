# REWIND 1999

## Primera entrega del proyecto integrado de ciberseguridad — MF0488_3

**Alumno:** Daniel León Martínez  
**Modalidad:** Individual

## 1. Descripción del proyecto

REWIND 1999 representa el servidor de un pequeño videoclub ficticio. Su servicio principal es una instalación de WordPress que puede utilizarse como catálogo de películas. WordPress se ejecuta en un contenedor Docker y guarda su información en MariaDB, situada en otro contenedor.

Ubuntu Server es el sistema anfitrión y se administra mediante SSH. Suricata está instalado directamente en Ubuntu para observar el tráfico dirigido a la máquina y generar registros y alertas. Todas las pruebas se realizaron dentro de una red NAT controlada de VMware.

En PF88 se busca construir una base estable, identificar las fuentes de registros y demostrar con pruebas reales que la infraestructura permite observar actividad normal y sospechosa. Las vulnerabilidades se añadirán en fases posteriores.

## 2. Configuración de la máquina virtual

| Elemento | Configuración comprobada |
|---|---|
| Hipervisor | VMware Workstation |
| Sistema | Ubuntu Server 22.04.5 LTS |
| Kernel | 5.15.0-191-generic |
| Arquitectura | x86_64 |
| Procesador | 1 vCPU |
| Memoria | 1,9 GiB visibles, equivalente a 2 GB configurados |
| Disco | 12 GB de capacidad máxima; aproximadamente 4 GB utilizados durante las pruebas |
| Red | NAT |
| Interfaz | `ens192` |
| IP durante las pruebas | `192.168.133.133/24` |
| Zona horaria | `Europe/Madrid` |
| Idioma y teclado | Español |

## 3. Arquitectura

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
        |        | red_backend                         |
        |        v                                     |
        |     MariaDB --> volumen persistente          |
        +----------------------------------------------+
```

WordPress pertenece a las redes `rewind_frontend` y `rewind_backend`. MariaDB solo pertenece a `rewind_backend`. La base de datos puede comunicarse con WordPress mediante el nombre de servicio `db`, pero su puerto 3306 no está publicado en Ubuntu.

Los volúmenes `rewind_wordpress_data` y `rewind_db_data` conservan los archivos de WordPress y los datos de MariaDB cuando se recrean los contenedores sin borrar esos volúmenes.

## 4. Componentes y puertos

| Componente | Tecnología | Función |
|---|---|---|
| Servidor | Ubuntu Server 22.04 | Sistema principal |
| Administración | OpenSSH | Acceso remoto y registro de autenticaciones |
| Contenedores | Docker Engine y Docker Compose | Despliegue reproducible |
| Aplicación | WordPress con Apache | Servicio web del videoclub |
| Base de datos | MariaDB | Persistencia de WordPress |
| IDS | Suricata | Observación del tráfico y generación de alertas |

| Servicio | Puerto | Expuesto | Función |
|---|---:|---|---|
| OpenSSH | 22/TCP | Sí | Administración de la VM |
| WordPress | 8080/TCP | Sí | Acceso a la aplicación web |
| MariaDB | 3306/TCP | No | Uso interno entre contenedores |

Durante PF88 se utiliza HTTP. El proxy inverso, los certificados y HTTPS pertenecen a MF0489.

## 5. Fuentes de registros

| Fuente | Consulta utilizada | Información disponible |
|---|---|---|
| Ubuntu | `journalctl` | Servicios, errores y actividad del sistema |
| SSH | `journalctl -u ssh` | Hora, IP, usuario y resultado de autenticación |
| WordPress/Apache | `sudo docker logs rewind-wordpress` | IP, hora, método, ruta y código HTTP |
| MariaDB | `sudo docker logs rewind-db` | Arranque, estado y errores de la base de datos |
| Docker Compose | `sudo docker compose ps` y `sudo docker compose logs` | Estado y registros de los servicios |
| Suricata | `/var/log/suricata/fast.log` | Alertas resumidas |
| Suricata | `/var/log/suricata/eve.json` | Eventos estructurados en JSON |

### Mapa de evidencias

| Acción | URL donde buscar (ruta o consulta) |
|---|---|
| Inicio, parada o error de un servicio Linux | `sudo journalctl -u SERVICIO` |
| Login SSH correcto o incorrecto | `sudo journalctl -u ssh` |
| Petición web correcta o error 404 | `sudo docker logs rewind-wordpress` |
| Arranque o error de la base de datos | `sudo docker logs rewind-db` |
| Salida de los servicios Docker | `sudo docker compose logs` |
| Inicio, parada o reinicio de un contenedor | `sudo docker events` durante la prueba; salida guardada en E14 |
| Ping que coincide con la regla propia | `/var/log/suricata/fast.log` y `/var/log/suricata/eve.json` |
| Tráfico del escaneo Nmap | `/var/log/suricata/eve.json` y la salida guardada de Nmap |

En este laboratorio se consultan los accesos SSH en el journal del sistema. La columna indica dónde buscar cada evidencia: puede ser una ruta de archivo o un comando, no necesariamente una dirección web.

## 6. Línea base

| Acción | Fuente | Detectada/registrada | Información obtenida |
|---|---|---|---|
| SSH correcto | Journal de SSH | Registrada | Hora, IP `192.168.133.1`, usuario y acceso aceptado |
| SSH incorrecto | Journal de SSH | Registrada | Hora, IP, usuario y autenticación fallida |
| Web válida | Log de Apache | Registrada | Método GET, ruta `/`, código 200 e IP |
| Web 404 | Log de Apache | Registrada | Método GET, ruta inexistente, código 404 e IP |
| Docker | Docker events y logs | Registrada | E14 conserva parada, arranque y reinicio del contenedor; respuesta final HTTP 200 |
| Ping | `fast.log` y `eve.json` | Alerta y registro | IP origen, destino, mensaje, hora y SID |
| Nmap | Nmap y Suricata EVE | Registrada | 22 y 8080 abiertos; E15 selecciona 1000 flujos por las IP y el intervalo del escaneo, sin alerta específica |

Un **evento** es una actividad que queda registrada. Una **alerta** aparece cuando el tráfico coincide con una regla. Un **incidente** requiere analizar el contexto y el impacto. El ping utilizado en estas pruebas genera una alerta, pero no constituye por sí solo un incidente.

## 7. Regla propia de Suricata

```text
alert icmp any any -> $HOME_NET any (msg:"PF88 - Ping detectado"; itype:8; sid:1000001; rev:1;)
```

| Parte | Explicación |
|---|---|
| `alert` | Genera una alerta cuando la regla coincide |
| `icmp` | Protocolo utilizado por ping |
| `any any` | Cualquier dirección y puerto de origen |
| `->` | Dirección del tráfico hacia el destino |
| `$HOME_NET` | Equipo protegido; durante la prueba fue `192.168.133.133/32` |
| `any` de destino | Sin restricción de puerto; ICMP no utiliza puertos TCP/UDP |
| `itype:8` | Solicitud ICMP Echo Request |
| `msg` | Texto que aparece en el registro |
| `sid:1000001` | Identificador único de la regla |
| `rev:1` | Primera revisión de la regla |

La configuración se validó con:

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml
```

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

## 8. Evidencias reales

### E01 — Sistema y recursos

![Sistema, kernel, recursos y disco](../docs/evidencias/PF88/capturas/E01.png)

Ubuntu, el kernel, la arquitectura, el procesador, la memoria y el disco cumplen los requisitos elegidos para la máquina.

### E02 — Red, hora e idioma

![Red, hora, idioma y teclado](../docs/evidencias/PF88/capturas/E02.png)

La interfaz `ens192` está activa y NTP mantiene el reloj sincronizado. La zona horaria es `Europe/Madrid`; el idioma y el teclado están configurados en español.

### E03 — Servicios y puertos

![Servicios y puertos publicados](../docs/evidencias/PF88/capturas/E03.png)

SSH, Docker y Suricata aparecen activos. El host escucha en 22 y 8080; MariaDB no está publicada en el host.

### E04 — WordPress y MariaDB

![Contenedores de WordPress y MariaDB](../docs/evidencias/PF88/capturas/E04.png)

Los dos contenedores están en ejecución y WordPress publica el puerto `8080:80`.

### E05 — Redes y volúmenes

![Redes y volúmenes Docker](../docs/evidencias/PF88/capturas/E05.png)

WordPress está conectado a frontend y backend. MariaDB solo aparece en backend. También existen los dos volúmenes persistentes.

### E06 — Registros SSH

![Login SSH aceptado y rechazado](../docs/evidencias/PF88/capturas/E06.png)

El journal muestra un acceso aceptado y otro rechazado para el mismo usuario desde Windows. Las contraseñas no aparecen en los registros.

### E07 — Registros web

![Respuestas web 200 y 404](../docs/evidencias/PF88/capturas/E07.png)

La portada devolvió 200 y la ruta `/no-existe-pf88` devolvió 404. Apache conservó IP, hora, método, ruta y código.

### E08 — Configuración de Suricata

![Configuración y validación de Suricata](../docs/evidencias/PF88/capturas/E08.png)

Suricata está activo y habilitado, utiliza `ens192`, protege la IP de la VM y carga la regla local. La validación terminó correctamente.

### E09 — Alerta ICMP

![Alerta ICMP en fast.log y eve.json](../docs/evidencias/PF88/capturas/E09.png)

Cuatro solicitudes de ping desde Windows generaron cuatro alertas con el SID `1000001` en `fast.log` y `eve.json`.

### E10 — Reconocimiento Nmap

![Nmap desde la máquina Kali autorizada](../docs/evidencias/PF88/capturas/E10.png)

Nmap, ejecutado desde la Kali autorizada `192.168.133.129`, encontró los puertos 22 y 8080 abiertos. El recuento de E10 incluye actividad anterior; E15 selecciona los registros por las IP y el intervalo del escaneo. La alerta específica no es obligatoria.

### E11 — Persistencia

![Persistencia después de recrear contenedores](../docs/evidencias/PF88/capturas/E11.png)

Antes y después de recrear los contenedores se mantuvieron un usuario, el título `REWIND 1999` y una respuesta HTTP 200. Los volúmenes conservaron los datos.

### E12 — WordPress accesible

![Portada de REWIND 1999](../docs/evidencias/PF88/capturas/E12-web-wordpress.png)

La aplicación se abrió desde Windows mediante el puerto 8080 y mostró WordPress en español.

### E13 — Correlación entre Apache y Suricata

![Petición HTTP registrada en dos fuentes](../docs/evidencias/PF88/capturas/E13.png)

Se conserva una petición externa de prueba con el mismo origen, ruta y resultado en dos registros independientes.

### E14 — Reinicio, permisos SSH y conservación de logs

![Comprobación de SSH, límites de logs y eventos Docker](../docs/evidencias/PF88/capturas/E14.png)

El reinicio quedó registrado y finalizó con HTTP 200. Los dos contenedores tienen límites de logs y SSH prohíbe acceso directo de root.

### E15 — Nmap limitado a su intervalo real

![Selección temporal de flujos de Nmap](../docs/evidencias/PF88/capturas/E15.png)

Se seleccionaron 1000 flujos hacia 1000 puertos desde Kali a Ubuntu. La consulta utiliza la hora de inicio del flujo y evita atribuir los totales históricos al escaneo.

### E16 — Portada del videoclub

![Catálogo ficticio creado con WordPress](../docs/evidencias/PF88/capturas/E16.png)

Se añadió una portada con tres películas ficticias mediante los bloques de WordPress. E12 conserva la vista inicial, anterior a esta personalización.

## 9. Problemas encontrados y soluciones

### 9.1 Configuración inicial de Suricata

Durante la primera instalación Suricata buscaba el archivo predeterminado `suricata.rules`, que no existía, y conservaba `eth0` como interfaz. Por ello el servicio no quedaba activo.

Se revisaron el estado del servicio y el journal. Después se corrigió el script para cargar `local.rules`, eliminar la referencia inexistente y sustituir `eth0` por la interfaz real `ens192`. Finalmente, `suricata -T` validó la configuración y el servicio quedó activo.

El procedimiento seguido fue:

```text
Problema -> Hipótesis -> Comprobación -> Solución -> Verificación
```

### 9.2 Aviso OverlayFS al arrancar

Al iniciar Ubuntu aparecía `overlayfs: idmapped layers are currently not supported`. Es un aviso del kernel sobre una función opcional de OverlayFS; en las pruebas realizadas no impidió el arranque ni el funcionamiento de Docker. Se comprobaron los servicios y los contenedores. Después se ajustó el nivel de mensajes de consola para que el aviso siga disponible en `journalctl -k`, pero no se escriba encima del prompt de login.

### 9.3 Teclado español

La imagen cloud no incluía inicialmente el mapa de consola español. Se instalaron los componentes de configuración de teclado, se estableció `XKBLAYOUT="es"`, se aplicó la configuración con `localectl` y se regeneró el inicio. Tras reiniciar, la captura E02 muestra `VC Keymap: es` y `X11 Layout: es`.

## 10. Conclusión

La infraestructura cumple la entrega PF88:

- Ubuntu Server y SSH funcionan.
- Docker Compose despliega WordPress y MariaDB.
- La base de datos no está expuesta al exterior.
- Los datos sobreviven a la recreación de los contenedores.
- Se han identificado los registros de SSH, web, Docker y Suricata.
- Suricata observa la interfaz correcta y utiliza `HOME_NET`.
- La regla propia genera una alerta real con tráfico de prueba.
- Se completó una línea base con actividad normal y sospechosa controlada.
- La infraestructura, scripts y explicaciones están documentados en GitHub.

Las credenciales, `.env`, la máquina virtual y sus discos se mantienen fuera del repositorio.
