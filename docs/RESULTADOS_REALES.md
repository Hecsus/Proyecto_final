# Resultados reales de PF88

Las pruebas se repitieron dentro de la red NAT privada de VMware. La VM protegida fue `192.168.133.133`; Windows usó `192.168.133.1` y Kali `192.168.133.129`.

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
| E13 | Apache y Suricata registran la misma IP, ruta y HTTP 404 | Las horas coinciden en el mismo segundo al convertir la zona horaria | Dos fuentes permiten relacionar la petición |
| E14 | Reinicio registrado, respuesta HTTP 200, límites de logs y root por SSH deshabilitado | Los cambios se comprobaron en los servicios | Se conserva la actividad y se limita el acceso directo de root |
| E15 | 1000 flujos hacia 1000 puertos entre las IP del laboratorio durante el escaneo | El recuento se limita a la prueba, no a todo el historial | Hay tráfico compatible con Nmap, sin alerta específica en esa selección |
| E16 | Portada con tres películas ficticias | WordPress representa la temática del videoclub | La aplicación tiene contenido de laboratorio |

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
| Nmap | Nmap y Suricata EVE | Registrada | 22 y 8080 abiertos; E15 selecciona 1000 flujos por las IP y el intervalo del escaneo, sin alerta específica |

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

El mensaje `overlayfs: idmapped layers are currently not supported` es un aviso del kernel relacionado con una función opcional de OverlayFS que Docker intenta consultar. En las pruebas realizadas no impidió arrancar ni se observaron fallos en los contenedores asociados a este aviso. Se comprobó que Docker, WordPress y MariaDB seguían activos. Se ajustó el nivel de mensajes de consola para que el aviso permanezca disponible en `journalctl -k` sin interrumpir la pantalla de login.

### Teclado español

La imagen cloud no incluía inicialmente el mapa de consola `es`. Se instalaron los paquetes de configuración de consola, se estableció `XKBLAYOUT="es"`, se aplicó `localectl` y se regeneró el inicio. Después del reinicio, E02 muestra `VC Keymap: es` y `X11 Layout: es`.

En los tres casos se siguió: problema, hipótesis, comprobación, solución y verificación.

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

