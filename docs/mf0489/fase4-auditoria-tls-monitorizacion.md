# Fase 4 — Preparación de auditoría TLS y monitorización

**Estado: pruebas realizadas desde Kali contra REWIND.** La guía conserva los pasos de reproducción y las tablas recogen los resultados reales. Solo se probará la VM del laboratorio. Preferiblemente usar Kali como cliente separado, para que las peticiones atraviesen la interfaz que monitoriza Suricata.

## 1. Línea base HTTPS

Comprobar contenedores, puertos, Suricata y `nginx -t`. Repetir las conexiones con `curl --cacert` y `openssl s_client` de la fase 3. Ahora observar el certificado que entrega el servicio real, la versión TLS y la cipher suite, no solo el archivo guardado en disco.

| Prueba | Resultado real | Evidencia |
|---|---|---|
| Contenedores y reverse proxy activos | Correcto | Compose y nginx -t |
| Puerto 443 accesible desde el cliente | Correcto desde Kali .129 | Conexión a REWIND .133 |
| Certificado y dominio válidos | SAN videoclub.rewind.test verificado | curl/OpenSSL |
| Verificación de confianza satisfactoria | Verification: OK | OpenSSL con CA |
| Versión TLS negociada | TLS 1.2 y TLS 1.3 en pruebas forzadas | OpenSSL |
| Cipher suite negociada | ECDHE-RSA-AES256-GCM-SHA384 / TLS_AES_256_GCM_SHA384 | OpenSSL |
| Aplicación funcionando | Portada y login 200; datos WordPress consultados | curl desde Kali |

## 2. Protocolos y algoritmos

Consultar la configuración activa con `sudo docker compose exec reverse-proxy nginx -T`; conservar solo los fragmentos necesarios y revisados. Debe permitir TLS 1.2/1.3 y excluir protocolos obsoletos.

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
| TLS 1.1 | Rechazado con alerta protocol version 70 | Sí; configuración activa solo TLS1.2/1.3 |
| TLS 1.2 | Negociación y confianza OK | Sí |
| TLS 1.3 | Negociación y confianza OK | Sí |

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
| IP origen y destino | Visibles en ambos sentidos | Visibles en ambos sentidos |
| Puerto de conexión | Visible | Visible |
| Método HTTP (GET, HEAD...) | GET visible | No visible como texto HTTP |
| Ruta solicitada (/mf0489-prueba-...) | Visible en petición y redirección | No visible en texto claro |
| Versión TLS / metadatos TLS | No procede para HTTP | Datos TLS; validar versión mediante cliente y logs |
| Contenido HTTP en texto claro | Visible en petición/redirección | No observado en la captura externa |
| Eventos disponibles en Suricata | Según flujo HTTP del ensayo | Alertas SID1000002; EVE TLS observado en algunas negociaciones |

## 4. Regla propia y correlación

Se conservaron las reglas de PF88 y se comprobó que el SID1000002 estaba libre en el archivo activo. Esta es la regla instalada, en su revisión 2:

```text
alert tcp any any -> $HOME_NET 443 (msg:"MF0489 - Conexion HTTPS observada"; flags:S; flow:to_server; sid:1000002; rev:2;)
```

Detecta un SYN hacia 443, no un ataque ni necesariamente una sesión TLS completada. Añadirla al `local.rules` activo solo después de verificar interfaz, HOME_NET e inclusión del archivo. Validar con `sudo suricata -T -c /etc/suricata/suricata.yaml`, aplicar el reinicio o recarga de la instalación y comprobar el servicio. La regla se instaló y verificó en /etc/suricata/rules/local.rules. La revisión 1 generó un aviso de dirección; se añadió flow:to_server y rev:2 y se validó sin ese aviso. Se repitió la correlación con la revisión 2.

El [formato de Nginx instalado](../../nginx/default.conf) incluye hora con zona, IP/puerto, petición, estado, protocolo TLS y cipher suite. Comprobar su salida real en Docker después de validar y recargar la configuración.

Con `fast.log` y los logs de Nginx visibles, generar desde el cliente una única petición con una ruta que no se haya usado antes, como `/mf0489-correlacion-02`. Conservar alerta y evento EVE con el SID real. Un registro flow no sustituye una alerta.

| Campo | Suricata | Nginx |
|---|---|---|
| Fecha y hora | 19/10/2026 10:48:49.356249 +0200 | 19/10/2026 08:48:49 +0000 |
| Dirección IP del cliente, si es visible | 192.168.133.129:51926 | 192.168.133.129:51926 |
| Dirección/puerto de destino | 192.168.133.133:443 | Entrada publicada 192.168.133.133:443 hacia Nginx |
| Acción o evento | SYN; SID1000002 rev2 | GET /mf0489-correlacion-02 |
| Resultado | Alerta de laboratorio | HTTP404 |
| Información TLS / HTTP observable | Conexión; no lectura de la URL cifrada | TLSv1.3 y TLS_AES_256_GCM_SHA384; ruta y estado HTTP |

Normalizar las zonas horarias y explicar diferencias de IP y puerto por NAT/Docker. Relacionar las fuentes por tiempo y conexiones observadas; no atribuir al IDS la lectura de la ruta cifrada que registra Nginx. Explicar evento, alerta e incidente: una prueba autorizada que activa la regla no demuestra un incidente.

## 5. Continuidad y seguridad

| Comprobación | Resultado real | Evidencia |
|---|---|---|
| HTTP redirige y HTTPS verifica sin -k | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| DNS coincide con SAN | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| TLS 1.2/1.3 y exclusión de TLS 1.1 en configuración activa | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| WordPress, MariaDB y datos conservados | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| Solo puertos necesarios publicados | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| Clave 600 y montajes Nginx de solo lectura | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| CA privada externa y secretos excluidos de GitHub | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |
| Suricata activo y alerta propia conservada | Comprobado en laboratorio | Salidas enlazadas de fases 2–5 |

Evidencias en `evidencias/fase4/`. Registrar cliente, servidor, interfaz, pruebas, resultados y problemas reales. La conclusión debe explicar cómo monitorizamos la web combinando conexiones del IDS y peticiones descifradas en Nginx.

## Evidencias e interpretación

[Resultados reales de fase 4](evidencias/fase4/README.md) y [correlación/continuidad final](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt). La captura controlada en ens192 recogió 75 paquetes, sin descartes del kernel, filtrados exclusivamente entre Kali y REWIND en 80/443. La ausencia de la URL en texto claro se interpreta junto con la validación TLS del cliente.

En esta instalación Suricata mostró datos del certificado en la prueba TLS1.2; no se presupone esa visibilidad en TLS1.3. EVE también identificó el intento TLS1.1 rechazado: ese evento no demuestra que se aceptara una sesión TLS1.1. La prueba de cliente recibió la alerta protocol version y la configuración activa permite solo TLS1.2/1.3.

Las horas de la tabla final son equivalentes: Ubuntu registra +0200 y Nginx +0000. En esta prueba IP y puerto de cliente coinciden en ambas fuentes; no fue necesario inventar una traducción NAT. La petición a una ruta inexistente devolvió404 de forma esperada. Es un evento y una alerta de una prueba autorizada, sin evidencia de un incidente.
