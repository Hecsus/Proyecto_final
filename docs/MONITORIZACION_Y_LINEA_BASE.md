# Monitorización, registros y línea base

## Mapa de evidencias

| Acción | URL donde buscar (ruta o consulta) |
|---|---|
| Login SSH | `journalctl -u ssh` |
| Petición web | `sudo docker logs rewind-wordpress` |
| Estado o salida de Docker | `sudo docker compose ps` y `sudo docker compose logs` |
| Inicio o error de un servicio | `journalctl -u SERVICIO` |
| Alerta IDS resumida | `/var/log/suricata/fast.log` |
| Evento IDS estructurado | `/var/log/suricata/eve.json` |

## Registros reales

La captura E06 contiene un login SSH correcto y uno incorrecto. En ambos casos se puede identificar la hora, la IP de origen, el usuario y el resultado.

![Registros SSH](evidencias/PF88/capturas/E06.png)

La captura E07 contiene una petición válida con código 200 y una ruta inexistente con código 404. Apache conserva la IP, la hora, el método, la ruta y el código HTTP.

![Registros web](evidencias/PF88/capturas/E07.png)

## Suricata

Suricata está activo, se inicia automáticamente y observa `ens192`. Durante la prueba, `HOME_NET` protegía `192.168.133.133/32`.

```text
alert icmp any any -> $HOME_NET any (msg:"PF88 - Ping detectado"; itype:8; sid:1000001; rev:1;)
```

| Parte | Significado |
|---|---|
| `alert` | Genera una alerta |
| `icmp` | Protocolo observado |
| `any any` | Cualquier origen |
| `->` | Tráfico dirigido al destino |
| `$HOME_NET` | Dirección protegida |
| `any` | Cualquier puerto de destino |
| `msg` | Mensaje de la alerta |
| `itype:8` | Solicitud de ping |
| `sid` | Identificador único |
| `rev` | Revisión de la regla |

![Configuración de Suricata](evidencias/PF88/capturas/E08.png)

![Alerta ICMP real](evidencias/PF88/capturas/E09.png)

## Línea base obligatoria

| Acción | Fuente | Detectada/registrada | Información obtenida |
|---|---|---|---|
| SSH correcto | Journal de SSH | Registrada | Hora, IP `192.168.133.1`, usuario `rewind` y acceso aceptado |
| SSH incorrecto | Journal de SSH | Registrada | Hora, IP, usuario y autenticación fallida |
| Web válida | Log de Apache | Registrada | IP, hora, GET, `/` y código 200 |
| Web 404 | Log de Apache | Registrada | IP, hora, GET, `/no-existe-pf88` y código 404 |
| Docker | Docker events y logs | Registrada | E14 conserva parada, arranque y reinicio del contenedor; respuesta final HTTP 200 |
| Ping | `fast.log` y `eve.json` | Detectada y registrada | Origen, destino, hora, mensaje y SID 1000001 |
| Nmap | Nmap y Suricata EVE | Registrada | 22 y 8080 abiertos; E15 selecciona 1000 flujos por las IP y el intervalo del escaneo, sin alerta específica |

![Nmap desde Kali](evidencias/PF88/capturas/E10.png)

Nmap se ejecutó desde la Kali autorizada `192.168.133.129` contra la VM `192.168.133.133`. Descubrió 22/TCP y 8080/TCP abiertos. La evidencia E15 acota 1000 flujos al intervalo y las IP del escaneo; no aparecen alertas en esa selección; el enunciado indica que esa alerta no es obligatoria.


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

![Correlación](evidencias/PF88/capturas/E13.png)

![Nmap filtrado](evidencias/PF88/capturas/E15.png)
