# Resultados reales de PF88

Las pruebas se repitieron el **16 de septiembre de 2026** dentro de la red NAT privada de VMware. La VM protegida fue `192.168.133.133`; Windows usó `192.168.133.1` y Kali `192.168.133.129`.

## Evidencias seleccionadas

| ID | Evidencia | Interpretación | Conclusión |
|---|---|---|---|
| E01 | Ubuntu 22.04.5, kernel 5.15.0-191, x86_64, 1 CPU, 1,9 GiB y disco de 12 GB | La VM cumple el sistema, kernel y recursos elegidos | El servidor base está preparado |
| E02 | `ens192` tiene `192.168.133.133/24`; NTP activo; zona Europe/Madrid; mapa de teclado `es` | La red y las horas de los registros son coherentes | Se puede correlacionar actividad entre fuentes |
| E03 | SSH, Docker y Suricata activos; se escuchan 22 y 8080 | Los servicios necesarios están disponibles | MariaDB no está publicada en el host |
| E04 | `rewind-wordpress` y `rewind-db` están activos | Aplicación y base de datos están separadas | Compose despliega la infraestructura mínima |
| E05 | WordPress está en frontend y backend; MariaDB solo en backend; existen dos volúmenes | La base de datos no publica puertos en el host | Los datos persistentes se separan de los contenedores |
| E06 | `Accepted password` y `Failed password` para `rewind` desde Windows | SSH registra usuario, IP, hora y resultado | Se distingue un acceso correcto de uno incorrecto |
| E07 | La portada devuelve 200 y `/no-existe-pf88` devuelve 404 | Apache conserva IP, hora, método, ruta y código | La actividad web queda registrada |
| E08 | Suricata está activo y habilitado, usa `ens192`, protege la IP y carga la regla local | `suricata -T` termina correctamente | La configuración del IDS es válida |
| E09 | `fast.log` y `eve.json` muestran SID 1000001 tras cuatro pings | El mismo tráfico aparece en formato breve y JSON | La regla propia genera alertas reales |
| E10 | Nmap desde Kali descubre 22 y 8080; EVE contiene tráfico desde Kali | No apareció una alerta específica de Nmap | E15 relaciona los flujos con el intervalo del escaneo |
| E11 | Antes y después de recrear contenedores hay un usuario, `REWIND 1999` y HTTP 200 | Los datos sobrevivieron porque los volúmenes no se eliminaron | La persistencia está comprobada |
| E12 | El navegador muestra `REWIND 1999` en español | La aplicación es accesible desde Windows | WordPress funciona correctamente |

![Red, hora, idioma y teclado comprobados](evidencias/PF88/capturas/E02.png)

## Línea base obligatoria

| Acción | Fuente | Detectada/registrada | Información obtenida |
|---|---|---|---|
| SSH correcto | Journal de SSH | Registrada | Hora, IP `192.168.133.1`, usuario `rewind` y acceso aceptado |
| SSH incorrecto | Journal de SSH | Registrada | Hora, IP, usuario y autenticación fallida |
| Web válida | Log de Apache | Registrada | IP, hora, método GET, ruta `/` y código 200 |
| Web 404 | Log de Apache | Registrada | IP, hora, método GET, ruta `/no-existe-pf88` y código 404 |
| Docker | Docker events y logs | Registrada | E14 conserva parada, arranque y reinicio del contenedor; respuesta final HTTP 200 |
| Ping | Suricata `fast.log` y `eve.json` | Detectada y registrada | IP origen/destino, mensaje, hora y SID 1000001 |
| Nmap | Nmap y Suricata EVE | Registrada | 22 y 8080 abiertos; E15 acota 1000 flujos a la IP y hora del escaneo, sin alerta específica |

![Registros SSH reales](evidencias/PF88/capturas/E06.png)

![Registros web reales](evidencias/PF88/capturas/E07.png)

![Reconocimiento Nmap real](evidencias/PF88/capturas/E10.png)

## Regla propia

```text
alert icmp any any -> $HOME_NET any (msg:"PF88 - Ping detectado"; itype:8; sid:1000001; rev:1;)
```

- `alert`: genera una alerta.
- `icmp`: observa el protocolo utilizado por ping.
- `any any`: acepta cualquier origen.
- `->`: indica tráfico dirigido al destino.
- `$HOME_NET`: representa la IP protegida.
- `any`: cualquier puerto de destino.
- `msg`: texto del registro.
- `itype:8`: limita la regla a solicitudes Echo Request.
- `sid`: identificador único.
- `rev`: versión de la regla.

![Alerta ICMP real](evidencias/PF88/capturas/E09.png)

## Problemas encontrados y soluciones

### Suricata

En la primera instalación, Suricata buscaba `suricata.rules`, que no existía, y conservaba `eth0` como interfaz. Se revisaron el estado del servicio y el journal. El script se corrigió para cargar `local.rules` y usar la interfaz real `ens192`. Después, `suricata -T` validó la configuración y el servicio quedó activo.

### Mensaje OverlayFS al arrancar

El mensaje `overlayfs: idmapped layers are currently not supported` es un aviso del kernel relacionado con una función opcional de OverlayFS que Docker intenta consultar. No impide arrancar ni afecta a los contenedores. Se comprobó que Docker, WordPress y MariaDB seguían activos. Se ajustó el nivel de mensajes de consola para que el aviso permanezca disponible en `journalctl -k` sin interrumpir la pantalla de login.

### Teclado español

La imagen cloud no incluía inicialmente el mapa de consola `es`. Se instalaron los paquetes de configuración de consola, se estableció `XKBLAYOUT="es"`, se aplicó `localectl` y se regeneró el inicio. Después del reinicio, E02 muestra `VC Keymap: es` y `X11 Layout: es`.

En los tres casos se siguió: problema, hipótesis, comprobación, solución y verificación.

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

