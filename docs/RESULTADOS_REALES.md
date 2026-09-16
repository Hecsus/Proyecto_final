# Resultados reales de PF88

Las pruebas se repitieron el **16 de septiembre de 2026** dentro de la red NAT privada de VMware. La VM protegida fue `192.168.133.133`; Windows usó `192.168.133.1` y Kali `192.168.133.129`.

## Evidencias seleccionadas

| ID | Evidencia | Interpretación | Conclusión |
|---|---|---|---|
| E01 | Ubuntu 22.04.5, kernel 5.15.0-191, x86_64, 1 CPU, 1,9 GiB y disco de 12 GB | La VM cumple el sistema, kernel y recursos elegidos | El servidor base está preparado |
| E02 | `ens192` tiene `192.168.133.133/24`; NTP activo; zona Europe/Madrid; mapa de teclado `es` | La red y las horas de los registros son coherentes | Se puede correlacionar actividad entre fuentes |
| E03 | SSH, Docker y Suricata activos; se escuchan 22 y 8080 | Los servicios necesarios están disponibles | MariaDB no está publicada en el host |
| E04 | `rewind-wordpress` y `rewind-db` están activos | Aplicación y base de datos están separadas | Compose despliega la infraestructura mínima |
| E05 | WordPress está en frontend y backend; MariaDB solo en backend; existen dos volúmenes | La base de datos queda aislada | Los datos persistentes se separan de los contenedores |
| E06 | `Accepted password` y `Failed password` para `rewind` desde Windows | SSH registra usuario, IP, hora y resultado | Se distingue un acceso correcto de uno incorrecto |
| E07 | La portada devuelve 200 y `/no-existe-pf88` devuelve 404 | Apache conserva IP, hora, método, ruta y código | La actividad web queda registrada |
| E08 | Suricata está activo y habilitado, usa `ens192`, protege la IP y carga la regla local | `suricata -T` termina correctamente | La configuración del IDS es válida |
| E09 | `fast.log` y `eve.json` muestran SID 1000001 tras cuatro pings | El mismo tráfico aparece en formato breve y JSON | La regla propia genera alertas reales |
| E10 | Nmap desde Kali descubre 22 y 8080; EVE contiene tráfico desde Kali | No apareció una alerta específica de Nmap | El reconocimiento produjo evidencias aunque no una firma |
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
| Docker | `docker compose ps` y logs | Registrada | Estado de WordPress y MariaDB y salida de los servicios |
| Ping | Suricata `fast.log` y `eve.json` | Detectada y registrada | IP origen/destino, mensaje, hora y SID 1000001 |
| Nmap | Salida de Nmap y Suricata EVE | Registrada parcialmente | Puertos 22 y 8080; eventos de flujo y DNS; sin alerta específica |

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
