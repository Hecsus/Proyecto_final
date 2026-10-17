# Fase 1 — Arquitectura prevista para HTTPS

Proyecto: REWIND 1999. Alumno: Daniel León Martínez. Modalidad: individual.

Esta fase describe cómo evolucionará la infraestructura de PF88. El diagrama representa el diseño previsto; Nginx y HTTPS todavía no están desplegados. Los servicios existentes no se modifican en esta actividad.

![Arquitectura prevista de REWIND 1999 con CA externa y HTTPS](arquitectura-pf89.svg)

## Cómo funcionará

El cliente accederá a `https://videoclub.rewind.test` por el puerto 443. Nginx recibirá la conexión TLS y utilizará el certificado del servidor y su clave privada. Después enviará la petición por HTTP al Apache de WordPress, dentro de Docker. WordPress seguirá consultando MariaDB por la red backend.

La CA emitirá el certificado desde un entorno de administración Linux independiente. Ese entorno estará fuera de la VM del proyecto y de la máquina que se exportará en el futuro. La CA no participa en cada visita a la web: firma el certificado previamente. Nginx utiliza ese certificado, pero no actúa como autoridad certificadora.

La clave de la CA, `ca.key`, permanecerá exclusivamente en el entorno de administración. El servidor conservará su propia clave, `servidor.key`. Solo se intercambiarán la solicitud CSR y los certificados públicos. El equipo concreto que administrará la CA se confirmará antes de generar las claves.

## Componentes y comunicaciones previstas

| Origen | Destino | Protocolo y puerto | Dónde circula | Función |
|---|---|---|---|---|
| Cliente del laboratorio | Nginx | HTTPS, TCP 443 | Red NAT del laboratorio | Acceso cifrado a WordPress |
| Nginx | WordPress/Apache | HTTP, TCP 80 | `rewind_frontend` | Enviar la petición después de terminar TLS |
| WordPress | MariaDB | Protocolo MariaDB, TCP 3306 | `rewind_backend` | Guardar y consultar datos |
| Administrador | Ubuntu | SSH, TCP 22 | Red NAT del laboratorio | Administración del servidor |
| Ubuntu y administrador de la CA | Entorno contrario | Transferencia controlada de archivos por SSH | Red del laboratorio | Enviar CSR y devolver certificados públicos |

| Red Docker | Componentes previstos |
|---|---|
| `rewind_frontend` | Nginx y WordPress |
| `rewind_backend` | WordPress y MariaDB |

En PF88 WordPress publica directamente el puerto 8080. Cuando se despliegue el proxy, se revisará esa publicación para que el acceso normal pase por Nginx. Esta fase no cambia todavía puertos, redes ni Compose. MariaDB seguirá sin publicar su puerto en Ubuntu.

## Certificados y claves

| Archivo | Ubicación prevista | Función |
|---|---|---|
| `ca.key` | Entorno A, fuera de Ubuntu del proyecto | Firmar certificados; privada y protegida con contraseña |
| `ca.crt` | Entorno A y copia pública en Ubuntu | Identificar la CA y verificar firmas |
| `servidor.key` | Ubuntu, `/etc/ssl/private/servidor.key` | Clave privada que utilizará Nginx |
| `servidor.csr` | Generada en Ubuntu y enviada a A | Solicitar el certificado sin transferir la clave privada |
| `servidor.crt` | Ubuntu, `/etc/ssl/certs/servidor.crt` | Identificar el servidor HTTPS |

## Qué podrá observar Suricata

Suricata se mantiene en Ubuntu y observa la interfaz de entrada de la VM. El nombre `ens192` corresponde a PF88 y se comprobará al arrancar la copia PF89. Podrá observar las conexiones entrantes y la información TLS que esté visible, pero no el contenido HTTP cifrado entre el navegador y Nginx. No se presupone que esa interfaz vea todo el tráfico interno de las redes Docker.

Para conocer las rutas web solicitadas se revisarán los logs de Nginx y WordPress. Se comprobará también qué dirección de origen registra cada servicio detrás del proxy. La prueba de ping y su regla ICMP seguirán comprobándose por separado.

## Explicación breve

HTTPS protege la comunicación desde el navegador hasta Nginx. Dentro de Docker se mantiene HTTP entre Nginx y WordPress y la conexión de base de datos entre WordPress y MariaDB. Estas comunicaciones internas no quedan cifradas por añadir HTTPS en la entrada. La CA permanece fuera del servidor para que su clave no forme parte de la futura máquina vulnerable.
