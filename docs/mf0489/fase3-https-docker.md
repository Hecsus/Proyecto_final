# Fase 3 — HTTPS con Nginx y Docker

**Estado: desplegada y comprobada desde Kali.** Nginx 1.30.6 publica 80/443; WordPress y MariaDB conservan sus volúmenes. El Compose principal está actualizado y las URL de WordPress son https://videoclub.rewind.test. Se verificó nginx -t y el acceso HTTPS con nuestra CA.

## Antes de modificar

Comprobar el arranque y la IP de la copia PF89. Desde el directorio del despliegue real en Ubuntu:

```bash
sudo docker compose ps
sudo docker compose ls
ss -tulnp
```

Si se reproduce la transición desde PF88, probar primero la web en su puerto 8080, sustituyendo la IP por la comprobada. En la VM PF89 ya desplegada se utiliza HTTPS en el 443; no se espera que 8080 siga accesible. Guardar configuración, copia de seguridad de MariaDB y datos persistentes, o una instantánea consistente con recuperación documentada. No utilizar `sudo docker compose down -v`: elimina volúmenes.

Verificar los certificados de fase 2 ya instalados y sus permisos. La aplicación es la imagen WordPress con Apache: recibe HTTP en el puerto 80 interno. No se necesita PHP-FPM ni rehacer WordPress o MariaDB.

## Cambios previstos

| Servicio | Antes, publicación al host | PF89 desplegado, publicación al host | Red Docker |
|---|---|---|---|
| Nginx `reverse-proxy` | No existe | 80 HTTP de redirección y 443 HTTPS | `net_frontend`, nombre real `rewind_frontend` |
| `wordpress` | 8080 hacia su 80 | Ninguna; acceso interno desde Nginx | `net_frontend` y `net_backend` |
| `db` | Ninguna | Ninguna | `net_backend`, nombre real `rewind_backend` |
| SSH del host | 22 | 22 | NAT del laboratorio |

Conservar imágenes y volúmenes existentes: `rewind_db_data` y `rewind_wordpress_data`. Mantener variables de conexión en `.env`, que no se publica. Nginx no necesita pertenecer a la red de MariaDB.

Al ejecutar esta fase, añadir al Compose existente un servicio como este y retirar únicamente la publicación `8080:80` de WordPress:

```yaml
  reverse-proxy:
    image: nginx:stable-alpine
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro
      - /etc/ssl/certs/servidor.crt:/etc/nginx/certs/servidor.crt:ro
      - /etc/ssl/private/servidor.key:/etc/nginx/certs/servidor.key:ro
    networks:
      - net_frontend
    depends_on:
      - wordpress
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"
```

Es un fragmento para integrar bajo `services`, no un Compose completo. `ports` publica puertos en Ubuntu; `volumes` monta configuración y certificados dentro del contenedor; `:ro` significa solo lectura. Nginx recibe la clave de servidor para TLS, nunca la clave de la CA. Antes del despliegue registrar la versión real de Nginx utilizada.

La [configuración desplegada](../../nginx/default.conf) dirige HTTP a HTTPS manteniendo el host y la ruta, permite TLS 1.2/1.3 y reenvía la petición a `wordpress:80`. Transmite Host, IP y protocolo original. El formato de log incluye hora con zona, IP y puerto de origen, petición, estado, versión TLS y cipher suite para la fase 4.

Validar y aplicar desde el directorio habitual de Ubuntu, conservando el nombre de proyecto y los volúmenes:

```bash
sudo docker compose config --quiet
sudo docker compose up -d
sudo docker compose ps
sudo docker compose exec reverse-proxy nginx -t
sudo docker compose logs --tail=50 reverse-proxy
```

Si hay errores, revisar primero los registros y corregirlos antes de continuar. Evitar imprimir `sudo docker compose config` sin `--quiet`, porque puede mostrar variables sensibles sustituidas.

## WordPress y persistencia

Revisar la configuración real de WordPress para comprobar que reconoce `X-Forwarded-Proto`. La imagen oficial incluye esta lógica por defecto, pero un `wp-config.php` persistente modificado puede requerir revisión. Actualizar de forma controlada las direcciones de WordPress y del sitio a `https://videoclub.rewind.test`, después de guardar el respaldo. No ejecutar sustituciones masivas sobre la base de datos sin un procedimiento apropiado.

Comprobar portada, enlace interno, login o administración y catálogo existente. Revisar redirecciones a la IP antigua, bucles, contenido mixto y errores 502. Una página estática de Nginx no demuestra que WordPress y MariaDB funcionen.

## Pruebas desde el cliente

En un cliente Linux del laboratorio, introducir la IP comprobada y la ruta al certificado público recibido. No copiar claves privadas. El marcador `IP_REAL_DE_LA_VM` se debe sustituir:

```bash
DOMINIO="videoclub.rewind.test"
IP_SERVIDOR="IP_REAL_DE_LA_VM"
CA_CERT="./ca.crt"
curl -I --resolve "${DOMINIO}:80:${IP_SERVIDOR}" "http://${DOMINIO}/"
curl -v --cacert "$CA_CERT" --resolve "${DOMINIO}:443:${IP_SERVIDOR}" "https://${DOMINIO}/" -o /dev/null
openssl s_client -connect "${IP_SERVIDOR}:443" -servername "$DOMINIO" \
  -CAfile "$CA_CERT" -verify_hostname "$DOMINIO" -verify_return_error -brief </dev/null
```

`--resolve` permite probar el nombre sin editar hosts. Para navegar normalmente, configurar después la resolución del nombre en el cliente. Abrir HTTPS por la IP no verifica un SAN que solo contiene DNS. `curl -k` no sirve como evidencia de confianza.

| Prueba | Resultado real | Evidencia |
|---|---|---|
| Sintaxis Compose y Nginx | Correctas | Configuración validada y nginx -t satisfactorio |
| Publicaciones y redes correctas | Nginx 80/443; WordPress y DB internos | docker compose ps e inspección de montajes/volúmenes |
| HTTP redirige a HTTPS conservando ruta | 301; mantiene /prueba-ruta?origen=pf89 | Prueba desde Kali |
| HTTPS confiable con nombre correcto | Verification OK; portada HTTP 200 | curl con CA y OpenSSL desde Kali |
| Portada, enlaces y login de WordPress | Portada y login 200; enlaces conservados a nombre HTTPS | Pruebas cliente y contenido consultado |
| Acceso al catálogo y datos anteriores conservados | Página Videoclub REWIND 1999 y datos persistentes accesibles | Página WordPress y consulta REST con ?rest_route= |

Guardar evidencias en `evidencias/fase3/`. Documentar IP, cliente, resolución del nombre, configuración activa, incidencias reales y recuperación. No afirmar resultados hasta hacer las pruebas.

Consulta de directivas: [proxy de Nginx](https://nginx.org/en/docs/http/ngx_http_proxy_module.html), [TLS de Nginx](https://nginx.org/en/docs/http/ngx_http_ssl_module.html) y [configuración oficial de WordPress para Docker](https://github.com/docker-library/wordpress/blob/master/wp-config-docker.php).

## Resultados e incidencias

[Pruebas de fase 3](evidencias/fase3/README.md). El despliegue real está en /home/rewind/Proyecto_final. Se respaldaron Compose, .env, SQL y archivos WordPress en /root/pf89-antes-https y se verificaron sus SHA256. La restauración controlada se documenta en fase 5.

WordPress tenía home y siteurl apuntando al HTTP de la IP y puerto anteriores. Se actualizaron mediante su API PHP después del respaldo. No se cambió el código de la aplicación. La ruta REST con enlaces amigables /wp-json/wp/v2/posts devolvió 404; la ruta equivalente mediante ?rest_route=/wp/v2/posts respondió 200 y devolvió los datos existentes, sin cambiar los enlaces permanentes del sitio. El uso de PHP en la consola se limitó a consultar y actualizar opciones de WordPress; no se instaló otra aplicación.
