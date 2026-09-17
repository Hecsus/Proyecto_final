# Explicación del proyecto

## Qué es REWIND 1999

Es la infraestructura de un videoclub ficticio. Ubuntu Server actúa como sistema principal. WordPress publica el catálogo y MariaDB guarda su información. Los dos servicios se ejecutan en contenedores separados. SSH permite administrar Ubuntu y Suricata registra y detecta tráfico.

## Por qué se utiliza WordPress

WordPress es la aplicación trabajada en clase. Su imagen oficial admite las variables necesarias para conectarse a MariaDB, por lo que la infraestructura se puede describir con un `docker-compose.yml` sencillo y reproducible.

## Docker Compose

`docker-compose.yml` describe los servicios, redes, volúmenes y variables. `docker compose up -d` lee ese archivo y crea la infraestructura en segundo plano. WordPress y MariaDB son servicios independientes.

## Puerto 8080

La relación `8080:80` significa que el puerto 8080 de Ubuntu conduce al puerto 80 del contenedor WordPress. La web se abre con `http://IP_DE_LA_VM:8080`.

## Base de datos interna

MariaDB no tiene una sección `ports`, por lo que el puerto 3306 no se publica en Ubuntu. WordPress utiliza `db:3306`: `db` es el nombre del servicio que Docker resuelve dentro de la red backend.

## Redes

La red frontend contiene WordPress. La red backend contiene WordPress y MariaDB. De este modo, la base de datos se comunica con la aplicación sin quedar publicada en el host.

## Volúmenes

Un contenedor se puede borrar y recrear. El volumen conserva los datos fuera del ciclo de vida del contenedor. La prueba E11 recreó los servicios sin utilizar `down -v` y mantuvo la instalación de WordPress.

## Registros

| Fuente | Consulta | Qué aporta |
|---|---|---|
| SSH | `journalctl -u ssh` | Hora, IP, usuario y resultado |
| WordPress/Apache | `docker logs rewind-wordpress` | IP, método, ruta y código HTTP |
| MariaDB | `docker logs rewind-db` | Inicio, estado y errores |
| Docker | Docker events y logs | Registrada | E14 conserva parada, arranque y reinicio del contenedor; respuesta final HTTP 200 |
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
7. Se recrean los contenedores y se comprueba que los volúmenes conservan los datos.

![Resumen de contenedores](evidencias/PF88/capturas/E04.png)

![Resumen de detección](evidencias/PF88/capturas/E09.png)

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


![Correlación real](evidencias/PF88/capturas/E13.png)
