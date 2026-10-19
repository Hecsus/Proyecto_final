# Fase 4 — Preparación de auditoría TLS y monitorización

**Estado: todas las pruebas pendientes.** Aplicar después de tener PKI y HTTPS funcionales. Solo se probará la VM del laboratorio. Preferiblemente usar Kali como cliente separado, para que las peticiones atraviesen la interfaz que monitoriza Suricata.

## 1. Línea base HTTPS

Comprobar contenedores, puertos, Suricata y `nginx -t`. Repetir las conexiones con `curl --cacert` y `openssl s_client` de la fase 3. Ahora observar el certificado que entrega el servicio real, la versión TLS y la cipher suite, no solo el archivo guardado en disco.

| Prueba | Resultado real | Evidencia |
|---|---|---|
| Contenedores y reverse proxy activos | Pendiente | Pendiente |
| Puerto 443 accesible desde el cliente | Pendiente | Pendiente |
| Certificado y dominio válidos | Pendiente | Pendiente |
| Verificación de confianza satisfactoria | Pendiente | Pendiente |
| Versión TLS negociada | Pendiente | Pendiente |
| Cipher suite negociada | Pendiente | Pendiente |
| Aplicación funcionando | Pendiente | Pendiente |

## 2. Protocolos y algoritmos

Consultar la configuración activa con `docker compose exec reverse-proxy nginx -T`; conservar solo los fragmentos necesarios y revisados. Debe permitir TLS 1.2/1.3 y excluir protocolos obsoletos.

Desde el cliente, con las variables de la fase 3 ya configuradas:

```bash
openssl s_client -connect "${IP_SERVIDOR}:443" -servername "$DOMINIO" \
  -CAfile "$CA_CERT" -verify_hostname "$DOMINIO" -verify_return_error -tls1_2 -brief </dev/null
openssl s_client -connect "${IP_SERVIDOR}:443" -servername "$DOMINIO" \
  -CAfile "$CA_CERT" -verify_hostname "$DOMINIO" -verify_return_error -tls1_3 -brief </dev/null
openssl s_client -connect "${IP_SERVIDOR}:443" -servername "$DOMINIO" -tls1_1 -brief </dev/null
```

La prueba TLS 1.1 debe fallar. Determinar si el cliente rechaza el intento antes de negociar o si lo rechaza el servidor. Contrastar con la configuración activa; un fallo del cliente por sí solo no prueba la configuración del servidor. No debilitar la configuración global para forzar la prueba.

| Protocolo | Resultado real | ¿Cumple el requisito? |
|---|---|---|
| TLS 1.1 | Pendiente | Pendiente |
| TLS 1.2 | Pendiente | Pendiente |
| TLS 1.3 | Pendiente | Pendiente |

Anotar para cada conexión válida su versión y cipher suite. Explicar la diferencia entre los algoritmos de la sesión TLS y el algoritmo que firma el certificado. Tras un cambio, ejecutar `nginx -t` y recargar Nginx antes de repetir la prueba.

## 3. Comparar HTTP y HTTPS

Identificar la interfaz de entrada real y comprobar que Suricata la monitoriza. El nombre de interfaz de PF88 es histórico hasta comprobar la copia. En Ubuntu, usar una terminal para la captura y otra en el cliente para la petición. Sustituir `INTERFAZ` por el nombre comprobado.

```bash
sudo tcpdump -i INTERFAZ -nn -s 0 -A 'tcp port 80'
```

Desde el cliente:

```bash
curl -v --resolve "${DOMINIO}:80:${IP_SERVIDOR}" "http://${DOMINIO}/mf0489-prueba-http" -o /dev/null
```

Terminar esa captura con Ctrl+C y repetir en Ubuntu para el puerto 443:

```bash
sudo tcpdump -i INTERFAZ -nn -s 0 -A 'tcp port 443'
```

Desde el cliente:

```bash
curl -v --cacert "$CA_CERT" --resolve "${DOMINIO}:443:${IP_SERVIDOR}" "https://${DOMINIO}/mf0489-prueba-https" -o /dev/null
```

La petición HTTP puede devolver redirección y la ruta HTTPS un 404; ambos son compatibles con la prueba si se interpreta el resultado real. Verificar TLS y observar la captura son comprobaciones complementarias. Revisar además eventos flow y tls disponibles en EVE. No asumir que siempre se ve SNI o el certificado: en TLS 1.3 el certificado viaja cifrado y los campos dependen de la captura y de la configuración.

| Elemento observado desde la interfaz externa | HTTP | HTTPS |
|---|---|---|
| IP origen y destino | Pendiente | Pendiente |
| Puerto de conexión | Pendiente | Pendiente |
| Método HTTP (GET, HEAD...) | Pendiente | Pendiente |
| Ruta solicitada (/mf0489-prueba-...) | Pendiente | Pendiente |
| Versión TLS / metadatos TLS | Pendiente | Pendiente |
| Contenido HTTP en texto claro | Pendiente | Pendiente |
| Eventos disponibles en Suricata | Pendiente | Pendiente |

## 4. Regla propia y correlación

Conservar las reglas de PF88. Comprobar los SID del archivo activo antes de elegir un número nuevo. La siguiente regla es una propuesta; el SID 1000002 parece libre en la copia del repositorio, pero hay que comprobarlo en la VM antes de instalarla:

```text
alert tcp any any -> $HOME_NET 443 (msg:"MF0489 - Conexion HTTPS observada"; flags:S; sid:1000002; rev:1;)
```

Detecta un SYN hacia 443, no un ataque ni necesariamente una sesión TLS completada. Añadirla al `local.rules` activo solo después de verificar interfaz, HOME_NET e inclusión del archivo. Validar con `sudo suricata -T -c /etc/suricata/suricata.yaml`, aplicar el reinicio o recarga de la instalación y comprobar el servicio. No se ha instalado todavía esta regla.

El [formato de Nginx preparado](../../nginx/default.conf) incluye hora con zona, IP/puerto, petición, estado, protocolo TLS y cipher suite. Comprobar su salida real en Docker después de validar y recargar la configuración.

Con `fast.log` y los logs de Nginx visibles, generar desde el cliente una única petición con una ruta que no se haya usado antes, como `/mf0489-correlacion-01`. Conservar alerta y evento EVE con el SID real. Un registro flow no sustituye una alerta.

| Campo | Suricata | Nginx |
|---|---|---|
| Fecha y hora | Pendiente | Pendiente |
| Dirección IP del cliente, si es visible | Pendiente | Pendiente |
| Dirección/puerto de destino | Pendiente | Pendiente |
| Acción o evento | Pendiente de observar | Pendiente de observar |
| Resultado | Pendiente | Pendiente |
| Información TLS / HTTP observable | Pendiente | Pendiente |

Normalizar las zonas horarias y explicar diferencias de IP y puerto por NAT/Docker. Relacionar las fuentes por tiempo y conexiones observadas; no atribuir al IDS la lectura de la ruta cifrada que registra Nginx. Explicar evento, alerta e incidente: una prueba autorizada que activa la regla no demuestra un incidente.

## 5. Continuidad y seguridad

| Comprobación | Resultado real | Evidencia |
|---|---|---|
| HTTP redirige y HTTPS verifica sin -k | Pendiente | Pendiente |
| DNS coincide con SAN | Pendiente | Pendiente |
| TLS 1.2/1.3 y exclusión de TLS 1.1 en configuración activa | Pendiente | Pendiente |
| WordPress, MariaDB y datos conservados | Pendiente | Pendiente |
| Solo puertos necesarios publicados | Pendiente | Pendiente |
| Clave 600 y montajes Nginx de solo lectura | Pendiente | Pendiente |
| CA privada externa y secretos excluidos de GitHub | Pendiente | Pendiente |
| Suricata activo y alerta propia conservada | Pendiente | Pendiente |

Evidencias en `evidencias/fase4/`. Registrar cliente, servidor, interfaz, pruebas, resultados y problemas reales. La conclusión debe explicar cómo monitorizamos la web combinando conexiones del IDS y peticiones descifradas en Nginx.
