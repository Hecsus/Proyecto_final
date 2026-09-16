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
| Docker | Compose y logs | Registrada | Estado y salida de WordPress y MariaDB |
| Ping | `fast.log` y `eve.json` | Detectada y registrada | Origen, destino, hora, mensaje y SID 1000001 |
| Nmap | Nmap y `eve.json` | Registrada parcialmente | Puertos 22 y 8080; flujo y DNS; sin alerta específica |

![Nmap desde Kali](evidencias/PF88/capturas/E10.png)

Nmap se ejecutó desde la Kali autorizada `192.168.133.129` contra la VM `192.168.133.133`. Descubrió 22/TCP y 8080/TCP abiertos. Suricata conservó eventos de red, aunque no generó una alerta específica de Nmap; el enunciado indica que esa alerta no es obligatoria.

