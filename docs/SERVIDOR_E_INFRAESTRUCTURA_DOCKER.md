# Servidor e infraestructura Docker

## Máquina virtual

La VM utiliza Ubuntu Server 22.04.5 LTS, kernel 5.15.0-191, 1 vCPU, 2 GB de RAM, disco máximo de 12 GB y red NAT. El disco queda por debajo del máximo de 20 GB indicado en el proyecto. Durante PF88 se utilizaron aproximadamente 4 GB; en las fases siguientes habrá que revisar el espacio disponible.

![Sistema y recursos](evidencias/PF88/capturas/E01.png)

## Servicios y puertos

| Servicio | Puerto | Expuesto | Función |
|---|---:|---|---|
| OpenSSH | 22/TCP | Sí, en la red NAT | Administración de Ubuntu |
| WordPress | 8080/TCP | Sí, en la red NAT | Aplicación web del videoclub |
| MariaDB | 3306/TCP | No | Base de datos interna |
| Suricata | No publica puerto | No | Monitorización de `ens192` |

![Servicios y puertos](evidencias/PF88/capturas/E03.png)

## Contenedores

`docker-compose.yml` define dos servicios:

- `wordpress`: ejecuta WordPress y Apache, publica `8080:80` y se conecta a frontend y backend.
- `db`: ejecuta MariaDB, se conecta solo a backend y no contiene `ports`.

WordPress localiza la base de datos mediante `db:3306`. `db` es el nombre interno que Docker resuelve dentro de la red backend.

![Contenedores activos](evidencias/PF88/capturas/E04.png)

## Redes y volúmenes

```text
Cliente -> 8080 -> WordPress ----> wordpress_data
                    |    |
       frontend <---+    +---> backend <--- MariaDB
                                             |
                                          db_data
```

WordPress pertenece a frontend y backend; MariaDB pertenece a backend. Las redes no son servicios atravesados en serie. frontend se reserva para incorporar el proxy en PF89. Actualmente Docker publica directamente Apache.

La base de datos no se publica porque su servicio no tiene una sección `ports`; WordPress accede a ella por la red backend. Los volúmenes `rewind_wordpress_data` y `rewind_db_data` mantienen los datos aunque se eliminen y creen de nuevo los contenedores.

![Redes y volúmenes](evidencias/PF88/capturas/E05.png)

La prueba E11 recreó los contenedores sin eliminar los volúmenes. Se conservaron un usuario de WordPress, el título `REWIND 1999` y la respuesta HTTP 200.

![Prueba de persistencia](evidencias/PF88/capturas/E11.png)

