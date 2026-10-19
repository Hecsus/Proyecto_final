# Fase 3 — Preparación de HTTPS con Nginx y Docker

**Estado: pendiente de ejecutar.** El Compose principal sigue siendo el de PF88. `nginx/default.conf` es una configuración preparada, todavía sin montar ni validar en la VM. No se han cambiado las URL de WordPress ni las redes del servidor.

## Antes de modificar

Comprobar el arranque y la IP de la copia PF89. Desde el directorio del despliegue real en Ubuntu:

```bash
docker compose ps
docker compose ls
ss -tulnp
```

Probar la web en su puerto actual (8080 según la configuración conservada), sustituyendo la IP por la comprobada. Guardar configuración, copia de seguridad de MariaDB y datos persistentes, o una instantánea consistente con recuperación documentada. No utilizar `docker compose down -v`: elimina volúmenes.

Verificar los certificados de fase 2 ya instalados y sus permisos. La aplicación es la imagen WordPress con Apache: recibe HTTP en el puerto 80 interno. No se necesita PHP-FPM ni rehacer WordPress o MariaDB.

## Cambios previstos

| Servicio | Antes, publicación al host | Después, publicación prevista | Red Docker |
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

La [configuración preparada](../../nginx/default.conf) dirige HTTP a HTTPS manteniendo el host y la ruta, permite TLS 1.2/1.3 y reenvía la petición a `wordpress:80`. Transmite Host, IP y protocolo original. El formato de log incluye hora con zona, IP y puerto de origen, petición, estado, versión TLS y cipher suite para la fase 4.

Validar y aplicar desde el directorio habitual de Ubuntu, conservando el nombre de proyecto y los volúmenes:

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
docker compose exec reverse-proxy nginx -t
docker compose logs --tail=50 reverse-proxy
```

Si hay errores, revisar primero los registros y corregirlos antes de continuar. Evitar imprimir `docker compose config` sin `--quiet`, porque puede mostrar variables sensibles sustituidas.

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
| Sintaxis Compose y Nginx | Pendiente | Pendiente |
| Publicaciones y redes correctas | Pendiente | Pendiente |
| HTTP redirige a HTTPS conservando ruta | Pendiente | Pendiente |
| HTTPS confiable con nombre correcto | Pendiente | Pendiente |
| Portada, enlaces y login de WordPress | Pendiente | Pendiente |
| Acceso al catálogo y datos anteriores conservados | Pendiente | Pendiente |

Guardar evidencias en `evidencias/fase3/`. Documentar IP, cliente, resolución del nombre, configuración activa, incidencias reales y recuperación. No afirmar resultados hasta hacer las pruebas.

Consulta de directivas: [proxy de Nginx](https://nginx.org/en/docs/http/ngx_http_proxy_module.html), [TLS de Nginx](https://nginx.org/en/docs/http/ngx_http_ssl_module.html) y [configuración oficial de WordPress para Docker](https://github.com/docker-library/wordpress/blob/master/wp-config-docker.php).
