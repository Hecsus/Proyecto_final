# Evidencias PF88

Las capturas muestran resultados reales de las pruebas en la VM y de la web abierta desde Windows. Los registros conservan sus fechas y horas originales para poder comparar la actividad. No se muestran contraseñas ni el archivo `.env`.

| ID | Prueba | Fuente | Estado |
|---|---|---|---|
| E01 | Ubuntu, kernel, recursos y disco | Terminal | Completada |
| E02 | IP, interfaz, hora, NTP, idioma y teclado | Terminal | Completada |
| E03 | Servicios activos y puertos publicados | `systemctl` y `ss` | Completada |
| E04 | WordPress y MariaDB activos | `sudo docker compose ps` | Completada |
| E05 | Redes y volúmenes | Docker | Completada |
| E06 | Login SSH correcto e incorrecto | Journal de SSH | Completada |
| E07 | Web correcta y recurso 404 | Log de Apache | Completada |
| E08 | Suricata, interfaz, HOME_NET, regla y validación | Configuración y servicio | Completada |
| E09 | Ping y alerta real | `fast.log` y `eve.json` | Completada |
| E10 | Nmap autorizado y eventos observados | Nmap y `eve.json` | Completada |
| E11 | Persistencia al recrear contenedores | MariaDB y HTTP | Completada |
| E12 | Página WordPress en español | Navegador | Completada |
| E13 | Misma petición HTTP en dos fuentes | Apache y Suricata | Completada |
| E14 | Reinicio, acceso SSH y límites de logs | Docker y SSH | Completada |
| E15 | Registros correspondientes al escaneo | Nmap, Suricata y SSH | Completada |
| E16 | Catálogo del videoclub | WordPress en el navegador | Completada |

## E01 — Sistema y recursos

![Ubuntu, kernel y recursos](evidencias/PF88/capturas/E01.png)

## E02 — Red, hora, idioma y teclado

![Red, hora, idioma y teclado](evidencias/PF88/capturas/E02.png)

## E03 — Servicios y puertos

![Servicios y puertos](evidencias/PF88/capturas/E03.png)

## E04 — WordPress y MariaDB

![Contenedores activos](evidencias/PF88/capturas/E04.png)

## E05 — Redes y volúmenes

![Redes y volúmenes Docker](evidencias/PF88/capturas/E05.png)

## E06 — Registros SSH

![Login correcto e incorrecto](evidencias/PF88/capturas/E06.png)

## E07 — Registros web

![Petición 200 y 404](evidencias/PF88/capturas/E07.png)

## E08 — Configuración de Suricata

![Suricata validado](evidencias/PF88/capturas/E08.png)

## E09 — Alerta ICMP real

![Alerta en fast.log y eve.json](evidencias/PF88/capturas/E09.png)

## E10 — Nmap desde Kali

![Nmap autorizado](evidencias/PF88/capturas/E10.png)

## E11 — Persistencia

![Datos conservados](evidencias/PF88/capturas/E11.png)

## E12 — Aplicación web

![Portada de REWIND 1999](evidencias/PF88/capturas/E12-web-wordpress.png)

La interpretación y la conclusión de cada prueba se explican en [Resultados reales](RESULTADOS_REALES.md).

## E13 — Correlación HTTP

La misma petición aparece en Apache y Suricata. Se comparan la IP, la ruta, el resultado y las horas originales.

![Correlación HTTP](evidencias/PF88/capturas/E13.png)

## E14 — SSH, logs y reinicio

Se comprueban los eventos del reinicio, el acceso directo de root deshabilitado y los límites de tamaño de los logs.

![SSH, logs y reinicio](evidencias/PF88/capturas/E14.png)

## E15 — Nmap filtrado

Se seleccionan los flujos del intervalo y de las IP del escaneo. También se indica qué registros no se conservan.

![Nmap filtrado](evidencias/PF88/capturas/E15.png)

## E16 — Catálogo del videoclub

WordPress muestra una portada con una tabla de tres películas ficticias.

![Catálogo del videoclub](evidencias/PF88/capturas/E16.png)
