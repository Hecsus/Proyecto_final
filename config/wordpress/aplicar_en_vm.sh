#!/bin/bash
set -euo pipefail

docker ps --format '{{.Names}}'
docker exec rewind-wordpress mkdir -p /tmp/rewind-web-nueva
docker cp /tmp/portada.html rewind-wordpress:/tmp/rewind-web-nueva/portada.html
docker cp /tmp/portada_en.html rewind-wordpress:/tmp/rewind-web-nueva/portada_en.html
for pagina in catalogo.html catalogo_en.html archivo.html archivo_en.html; do
  docker cp "/tmp/$pagina" "rewind-wordpress:/tmp/rewind-web-nueva/$pagina"
done
docker cp /tmp/estilo.css rewind-wordpress:/tmp/rewind-web-nueva/estilo.css
docker cp /tmp/actualizar_portada.php rewind-wordpress:/tmp/rewind-web-nueva/actualizar_portada.php
docker cp /tmp/gsap.min.js rewind-wordpress:/tmp/rewind-web-nueva/gsap.min.js
docker cp /tmp/animacion.js rewind-wordpress:/tmp/rewind-web-nueva/animacion.js
docker cp /tmp/rewind-animacion.php rewind-wordpress:/tmp/rewind-web-nueva/rewind-animacion.php
docker exec rewind-wordpress mkdir -p /var/www/html/wp-content/uploads/1999
docker exec rewind-wordpress mkdir -p /tmp/rewind-web-nueva/posters /var/www/html/wp-content/uploads/1999/posters
docker cp /tmp/posters/. rewind-wordpress:/tmp/rewind-web-nueva/posters/
docker cp /tmp/posters/. rewind-wordpress:/var/www/html/wp-content/uploads/1999/posters/
docker exec rewind-wordpress sh -c 'chmod 0644 /var/www/html/wp-content/uploads/1999/posters/*.jpg'
docker cp /tmp/gsap.min.js rewind-wordpress:/var/www/html/wp-content/uploads/1999/gsap.min.js
docker cp /tmp/animacion.js rewind-wordpress:/var/www/html/wp-content/uploads/1999/animacion.js
docker exec rewind-wordpress chmod 0644 /var/www/html/wp-content/uploads/1999/gsap.min.js /var/www/html/wp-content/uploads/1999/animacion.js
docker exec rewind-wordpress mkdir -p /var/www/html/wp-content/mu-plugins
docker cp /tmp/rewind-animacion.php rewind-wordpress:/var/www/html/wp-content/mu-plugins/rewind-animacion.php
docker exec rewind-wordpress chmod 0644 /var/www/html/wp-content/mu-plugins/rewind-animacion.php
docker exec rewind-wordpress php -l /tmp/rewind-web-nueva/actualizar_portada.php
docker exec rewind-wordpress php -l /var/www/html/wp-content/mu-plugins/rewind-animacion.php
docker exec -u www-data rewind-wordpress php /tmp/rewind-web-nueva/actualizar_portada.php
docker cp rewind-wordpress:/tmp/rewind-web-respaldo/portada_anterior.html /tmp/rewind_portada_anterior.html
docker cp rewind-wordpress:/tmp/rewind-web-respaldo/css_anterior.css /tmp/rewind_css_anterior.css
