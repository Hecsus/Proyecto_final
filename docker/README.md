# Docker

PF88 utiliza las imágenes oficiales `wordpress:7.0.2-php8.3-apache` y `mariadb:11.4`, declaradas en el archivo `docker-compose.yml` de la raíz.

No hace falta un Dockerfile propio en esta fase porque no se modifica la imagen. La configuración se mantiene en Docker Compose para que otra persona pueda reproducir los dos servicios, sus redes y sus volúmenes.

Comprobaciones principales:

```bash
docker compose config
docker compose up -d
docker compose ps
docker images
```

