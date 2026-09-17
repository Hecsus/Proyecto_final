# Monitorización, registros y línea base

## Mapa de evidencias

| Acción | Dónde buscar |
|---|---|
| Login SSH | `journalctl -u ssh` |
| Petición web | `docker logs rewind-wordpress` |
| Estado o salida de Docker | `docker compose ps` y `docker compose logs` |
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
| Nmap | Nmap y Suricata EVE | Registrada | 22 y 8080 abiertos; E15 acota 1000 flujos a la IP y hora del escaneo, sin alerta específica |

![Nmap desde Kali](evidencias/PF88/capturas/E10.png)

Nmap se ejecutó desde la Kali autorizada `192.168.133.129` contra la VM `192.168.133.133`. Descubrió 22/TCP y 8080/TCP abiertos. La evidencia E15 acota 1000 flujos al intervalo y las IP del escaneo; no aparecen alertas en esa selección; el enunciado indica que esa alerta no es obligatoria.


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

![Correlación](evidencias/PF88/capturas/E13.png)

![Nmap filtrado](evidencias/PF88/capturas/E15.png)
