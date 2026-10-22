# Docker

El Compose actual de PF89 utiliza las imágenes oficiales `wordpress:7.0.2-php8.3-apache`, `mariadb:11.4` y `nginx:stable-alpine`. Nginx publica los puertos 80 y 443; WordPress y MariaDB se comunican por las redes Docker sin publicar directamente sus puertos en el host.

No hace falta un Dockerfile propio porque no se modifican las imágenes. La configuración se mantiene en Docker Compose, y los datos de WordPress y MariaDB se conservan en volúmenes. El arranque requiere haber instalado los certificados y la clave del servidor según la [fase 2](../docs/mf0489/fase2-pki.md).

Comprobaciones principales:

```bash
sudo docker compose config --quiet
sudo docker compose up -d
sudo docker compose ps
sudo docker compose exec -T reverse-proxy nginx -t
sudo docker images
```

`config --quiet` valida la configuración sin imprimir las variables sustituidas, que pueden contener contraseñas. La cuenta rewind utiliza sudo para administrar Docker. Para arrancar con espera de MariaDB y comprobación de HTTPS, usar [el script de arranque](../scripts/06_arrancar_servicios.sh).

