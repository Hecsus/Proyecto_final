# Explicación del proyecto

## Qué es REWIND 1999

Es la infraestructura de un videoclub ficticio. Ubuntu Server actúa como sistema principal. WordPress publica el catálogo y MariaDB guarda su información. Los dos servicios se ejecutan en contenedores separados. SSH permite administrar Ubuntu y Suricata registra y detecta tráfico.

## Por qué se utiliza WordPress

WordPress es la aplicación trabajada en clase. Su imagen oficial admite las variables necesarias para conectarse a MariaDB, por lo que la infraestructura se puede describir con un `docker-compose.yml` sencillo y reproducible.

## Docker Compose

`docker-compose.yml` describe los servicios, redes, volúmenes y variables. `sudo docker compose up -d` lee ese archivo y crea la infraestructura en segundo plano. WordPress y MariaDB son servicios independientes.

## Puerto 8080

La relación `8080:80` significa que el puerto 8080 de Ubuntu conduce al puerto 80 del contenedor WordPress. La web se abre con `http://IP_DE_LA_VM:8080`.

## Base de datos interna

MariaDB no tiene una sección `ports`, por lo que el puerto 3306 no se publica en Ubuntu. WordPress utiliza `db:3306`: `db` es el nombre del servicio que Docker resuelve dentro de la red backend.

## Redes

La red frontend contiene WordPress. La red backend contiene WordPress y MariaDB. De este modo, la base de datos se comunica con la aplicación sin quedar publicada en el host.

## Volúmenes

Un contenedor se puede borrar y recrear. El volumen conserva los datos aunque se borre y se cree de nuevo el contenedor, siempre que no se elimine el volumen. La prueba E11 recreó los servicios sin utilizar `down -v` y mantuvo la instalación de WordPress.

## Registros

| Fuente | Consulta | Qué aporta |
|---|---|---|
| SSH | `journalctl -u ssh` | Hora, IP, usuario y resultado |
| WordPress/Apache | `sudo docker logs rewind-wordpress` | IP, método, ruta y código HTTP |
| MariaDB | `sudo docker logs rewind-db` | Inicio, estado y errores |
| Docker | `sudo docker events` y logs | E14 conserva parada, arranque y reinicio; respuesta final HTTP 200 |
| Suricata | `fast.log` y `eve.json` | Alertas breves y eventos JSON |

## Suricata

Suricata es un IDS: observa el tráfico y genera eventos o alertas, pero no bloquea. `HOME_NET` representa la IP protegida. La regla propia detecta solicitudes de ping ICMP hacia esa IP. El ping de prueba genera una alerta, pero una alerta no se considera automáticamente un incidente.

## Evento, alerta e incidente

- **Evento:** actividad registrada, por ejemplo una petición web.
- **Alerta:** evento que coincide con una regla, por ejemplo el ping con SID 1000001.
- **Incidente:** situación confirmada después de analizar contexto, impacto y alcance.

## Cómo explicar la prueba completa

1. Se comprueba que Ubuntu, la red y la hora son correctos.
2. Se verifica que SSH, Docker y Suricata están activos.
3. Docker Compose mantiene WordPress y MariaDB en contenedores separados.
4. Se localizan un login correcto, uno incorrecto, una web 200 y una web 404.
5. Se valida Suricata y se genera una alerta de ping desde otra máquina.
6. Se ejecuta Nmap desde la Kali autorizada y se comparan sus resultados con EVE.
7. Se guardan los logs antes de recrear los contenedores y se comprueba que los volúmenes conservan los datos.

![Resumen de contenedores](evidencias/PF88/capturas/E04.png)

![Resumen de detección](evidencias/PF88/capturas/E09.png)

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


![Correlación real](evidencias/PF88/capturas/E13.png)
