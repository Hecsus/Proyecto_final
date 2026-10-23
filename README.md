![REWIND 1999 — Videoclub de laboratorio](docs/assets/rewind-portada.svg)

# 🎬 REWIND 1999

**Daniel León Martínez · Modalidad individual · Proyecto integrado de ciberseguridad**

Un videoclub ficticio para aprender a desplegar, administrar, proteger y monitorizar una infraestructura Linux. WordPress muestra el catálogo, MariaDB conserva los datos y Nginx ofrece acceso mediante HTTPS. El contenido del videoclub es ficticio y las pruebas se limitan al laboratorio.

**📚 [Fases de PF89](docs/mf0489/README.md) · 🛠️ [Scripts](scripts/README.md) · 🧪 [Evidencias](#-evidencias-de-pf89) · 📄 [Informe PDF](entrega/PF89_REWIND_1999.pdf)**

## 🧭 Estado del proyecto

| Parte | Qué contiene | Dónde consultarla |
|---|---|---|
| PF88 · Infraestructura y monitorización | Ubuntu, SSH, Docker, WordPress, MariaDB, Suricata y línea base | [Resultados de PF88](docs/RESULTADOS_REALES.md) |
| PF89 · Comunicaciones seguras | CA externa, certificados, Nginx, HTTPS, auditoría TLS y correlación de registros | [Guías de las cinco fases](docs/mf0489/README.md) |
| Reproducción | Comandos explicados y scripts por tarea | [Orden de despliegue](docs/mf0489/guia-despliegue.md) y [scripts de PF89](scripts/pf89/README.md) |

La versión actual se encuentra en `main`. La entrega de PF88 se conserva en la rama `pf88-entrega` y en su carpeta independiente. Las evidencias distinguen las pruebas originales de las revisiones posteriores; una actualización de documentación no implica haber repetido todo el laboratorio.

## 🖥️ Componentes y puertos

| Componente | Tecnología | Función |
|---|---|---|
| Servidor REWIND | Ubuntu Server 22.04.5 en VMware | Alojar servicios, contenedores y registros |
| Administración | OpenSSH | Acceso remoto al servidor |
| Contenedores | Docker Engine y Docker Compose | Definir servicios, redes y volúmenes |
| Aplicación | WordPress con Apache | Mostrar el catálogo del videoclub |
| Base de datos | MariaDB | Conservar los datos de WordPress |
| Entrada HTTPS | Nginx | Presentar el certificado y reenviar las peticiones a WordPress |
| IDS | Suricata en Ubuntu | Observar tráfico y generar eventos y alertas |
| CA y cliente | Kali, separada de REWIND | Emitir certificados y realizar las pruebas |

| Servicio | Puerto | Expuesto en REWIND | Función |
|---|---|---|---|
| SSH | TCP 22 | Sí, en la red de laboratorio | Administración |
| Nginx HTTP | TCP 80 | Sí, en la red de laboratorio | Redirigir a HTTPS |
| Nginx HTTPS | TCP 443 | Sí, en la red de laboratorio | Acceso al videoclub |
| WordPress/Apache | TCP 80 interno | No | Recibir peticiones de Nginx |
| MariaDB | TCP 3306 interno | No | Atender a WordPress por la red backend |

La VM utiliza NAT. Los puertos publicados por Docker son accesibles dentro de la red autorizada del laboratorio; no se utiliza modo puente. El antiguo puerto 8080 corresponde a PF88 y ya no es la entrada de PF89.

## 🏗️ Arquitectura

![Arquitectura de PF89: cliente, CA externa, Nginx, WordPress y MariaDB](docs/mf0489/arquitectura-pf89.svg)

**Cliente → HTTPS → Nginx → HTTP interno → WordPress → MariaDB**

| Red Docker | Servicios conectados |
|---|---|
| `rewind_frontend` | Nginx y WordPress |
| `rewind_backend` | WordPress y MariaDB |

TLS termina en Nginx. Añadir HTTPS en la entrada no cifra por sí solo las comunicaciones internas de Docker. La CA permanece en Kali; su clave privada nunca forma parte del servidor REWIND. Los volúmenes `rewind_wordpress_data` y `rewind_db_data` conservan los datos al recrear contenedores.

## 📚 Documentación de PF89

| Fase | Qué se explica | Guía |
|---|---|---|
| 1 · Arquitectura | Componentes, conexiones y límites del cifrado | [Ver fase 1](docs/mf0489/fase1-arquitectura.md) |
| 2 · PKI | CA, clave del servidor, CSR, firma y verificaciones | [Ver fase 2](docs/mf0489/fase2-pki.md) |
| 3 · HTTPS | Nginx, Compose, WordPress y persistencia | [Ver fase 3](docs/mf0489/fase3-https-docker.md) |
| 4 · Auditoría y monitorización | Protocolos TLS, visibilidad del tráfico y correlación | [Ver fase 4](docs/mf0489/fase4-auditoria-tls-monitorizacion.md) |
| 5 · Entrega y recuperación | Reproducción, recuperación SQL y continuidad | [Ver fase 5](docs/mf0489/fase5-entrega-final.md) |

📄 **Informe:** [Markdown](entrega/PF89_REWIND_1999.md) · [PDF](entrega/PF89_REWIND_1999.pdf)

🔎 **Consulta adicional:** [Requisitos y tablas](docs/mf0489/revision-requisitos.md) · [Incidencias y soluciones](docs/mf0489/incidencias.md)

## 🛠️ Scripts para repetir las tareas

| Grupo | Contenido | Acceso |
|---|---|---|
| Preparación inicial | Instalación de SSH, Docker y Suricata | [Índice general](scripts/README.md) |
| PKI de PF89 | Crear CA y CSR, firmar y verificar certificados | [Scripts 07–10](scripts/pf89/README.md) |
| Pruebas HTTPS | Comprobar HTTP, HTTPS y TLS desde Kali | [Script 11](scripts/pf89/11_comprobar_https.sh) |
| Registros y arranque | Conservar logs y arrancar los servicios de PF89 | [Índice general](scripts/README.md) |

Lee las instrucciones antes de ejecutar: cada script indica si corresponde a Kali o a REWIND. Para recrear claves utiliza una copia nueva del laboratorio. Los scripts nuevos de reproducción no cambian las evidencias de la ejecución original ni deben ejecutarse para sobrescribir sus claves.

🧪 [Comprobaciones de los scripts](docs/mf0489/evidencias/scripts/README.md): generación y firma en un ensayo aislado, protecciones contra sobrescritura y HTTPS desde Kali.

## 🧪 Evidencias de PF89

Los resultados se conservan en archivos de texto con un índice por fase. Una evidencia muestra lo observado; la guía explica su significado y sus límites.

| Fase | Evidencias | Qué permiten comprobar |
|---|---|---|
| 2 · PKI | [CA y certificados](docs/mf0489/evidencias/fase2/README.md) | Creación, CSR, firma y verificación |
| 3 · HTTPS | [Pruebas de HTTPS](docs/mf0489/evidencias/fase3/README.md) | Respaldo previo, conexión desde Kali y negociación TLS |
| 4 · Auditoría | [TLS, Suricata y correlación](docs/mf0489/evidencias/fase4/README.md) | Captura HTTP/HTTPS, regla propia y relación entre alertas y logs |
| 5 · Continuidad | [Recuperación y arranque](docs/mf0489/evidencias/fase5/README.md) | Importación SQL, persistencia, arranque y revisión local de HTTPS |

## 🗂️ Primera entrega: PF88

- [Servidor e infraestructura Docker](docs/SERVIDOR_E_INFRAESTRUCTURA_DOCKER.md).
- [Monitorización y línea base](docs/MONITORIZACION_Y_LINEA_BASE.md).
- [Resultados reales](docs/RESULTADOS_REALES.md) e [índice de evidencias](docs/EVIDENCIAS_PF88.md).
- [Informe Markdown](entrega/PF88_REWIND_1999.md) e [informe PDF](entrega/PF88_REWIND_1999.pdf).

## 🔐 Archivos públicos y privados

El repositorio contiene configuraciones, scripts, certificados públicos, CSR y evidencias revisadas. Las contraseñas, claves privadas, `.env` real, copias de seguridad y VM quedan fuera. [.env.example](.env.example) muestra las variables necesarias con valores de ejemplo y [.gitignore](.gitignore) define las exclusiones.

Las credenciales se conservan por separado. El material personal de aprendizaje tampoco forma parte de la entrega pública del repositorio.
