![REWIND 1999 — Cabecera del videoclub](docs/assets/rewind-readme-estilo-web.svg)

# 🎬 REWIND 1999

**Daniel León Martínez · Modalidad individual · Proyecto integrado de ciberseguridad**

Un videoclub ficticio para aprender a desplegar, administrar, proteger y monitorizar una infraestructura Linux. WordPress muestra la portada, un catálogo y el archivo del reto en español e inglés; MariaDB conserva los datos y Nginx ofrece acceso mediante HTTPS. El contenido del videoclub es ficticio y las pruebas se limitan al laboratorio.

**🗂️ [PF88](docs/EVIDENCIAS_PF88.md) · 🔐 [PF89](docs/mf0489/README.md) · 📼 [PF90](docs/mf0490/README.md) · 🛠️ [Scripts](scripts/README.md) · 🧪 [Evidencias PF89](#-evidencias-de-pf89)**

## 🧭 Estado del proyecto

| Parte | Qué contiene | Dónde consultarla |
|---|---|---|
| PF88 · Infraestructura y monitorización | Ubuntu, SSH, Docker, WordPress, MariaDB, Suricata y línea base | [Resultados de PF88](docs/RESULTADOS_REALES.md) |
| PF89 · Comunicaciones seguras | CA externa, certificados, Nginx, HTTPS, auditoría TLS y correlación de registros | [Guías de las cinco fases](docs/mf0489/README.md) |
| PF90 · Reto de laboratorio | Una ruta directa y tres alternativas opcionales, probadas desde Kali y en TryHackMe | [Resumen público de PF90](docs/mf0490/README.md) |

PF88 y PF89 son la base de la máquina final. PF90 se preparó sobre una copia independiente para conservar la versión anterior. La ficha del jugador y la Room no revelan la solución. Este repositorio sí incluye un [archivo de spoilers](docs/mf0490/spoilers.md), señalado como tal, que explica las rutas para quien quiera consultarlas después de jugar. Las credenciales literales, las claves privadas y los valores de las banderas quedan fuera del repositorio.

## 🖥️ Componentes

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
| Servicios de PF90 | DNS y FTP en el host | Ofrecer dos rutas opcionales del reto |

### 🔌 Puertos

| Servicio | Puerto | Expuesto en REWIND | Función |
|---|---|---|---|
| SSH | TCP 22 | Sí, en la red de laboratorio | Administración y acceso del reto |
| Nginx HTTP | TCP 80 | Sí, en la red de laboratorio | Redirigir a HTTPS |
| Nginx HTTPS | TCP 443 | Sí, en la red de laboratorio | Acceso al videoclub |
| WordPress/Apache | TCP 80 interno | No | Recibir peticiones de Nginx |
| MariaDB | TCP 3306 interno | No | Atender a WordPress por la red backend |
| FTP de PF90 | TCP 21 | Sí, solo en la red de laboratorio | Pista opcional del almacén |
| DNS de PF90 | TCP/UDP 53 | Sí, solo en la red de laboratorio | Pista opcional de la cabina |

La VM utiliza NAT. Los puertos publicados por Docker son accesibles dentro de la red autorizada del laboratorio; no se utiliza modo puente. El puerto 8080 se utilizó en PF88; la web actual entra por 80 y 443.

## 🏗️ Arquitectura

![Arquitectura de PF89: cliente, CA externa, Nginx, WordPress y MariaDB](docs/mf0489/arquitectura-pf89.svg)

El esquema muestra la base implantada en PF89. PF90 conserva esa estructura y añade DNS y FTP en el host para dos rutas opcionales del reto.

**Cliente → HTTPS → Nginx → HTTP interno → WordPress → MariaDB**

| Red Docker | Servicios conectados |
|---|---|
| `rewind_frontend` | Nginx y WordPress |
| `rewind_backend` | WordPress y MariaDB |

TLS termina en Nginx. Añadir HTTPS en la entrada no cifra por sí solo las comunicaciones internas de Docker. MariaDB no publica un puerto hacia fuera. La CA permanece en Kali; su clave privada nunca forma parte del servidor REWIND. Los volúmenes `rewind_wordpress_data` y `rewind_db_data` conservan los datos al recrear contenedores.

## 🗂️ Primera entrega: PF88

- [Servidor e infraestructura Docker](docs/SERVIDOR_E_INFRAESTRUCTURA_DOCKER.md).
- [Monitorización y línea base](docs/MONITORIZACION_Y_LINEA_BASE.md).
- [Resultados reales](docs/RESULTADOS_REALES.md) e [índice de evidencias](docs/EVIDENCIAS_PF88.md).
- [Informe Markdown](entrega/PF88_REWIND_1999.md) e [informe PDF](entrega/PF88_REWIND_1999.pdf).

## 📚 Documentación de PF89

| Fase | Qué se explica | Guía |
|---|---|---|
| 1 · Arquitectura | Componentes, conexiones y límites del cifrado | [Ver fase 1](docs/mf0489/fase1-arquitectura.md) |
| 2 · PKI | CA, clave del servidor, CSR, firma y verificaciones | [Ver fase 2](docs/mf0489/fase2-pki.md) |
| 3 · HTTPS | Nginx, Compose, WordPress y persistencia | [Ver fase 3](docs/mf0489/fase3-https-docker.md) |
| 4 · Auditoría y monitorización | Protocolos TLS, visibilidad del tráfico y correlación | [Ver fase 4](docs/mf0489/fase4-auditoria-tls-monitorizacion.md) |
| 5 · Entrega y recuperación | Reproducción, recuperación SQL y continuidad | [Ver fase 5](docs/mf0489/fase5-entrega-final.md) |

📄 **Informe de PF89:** [Markdown](entrega/PF89_REWIND_1999.md) · [PDF](entrega/PF89_REWIND_1999.pdf). Las evidencias detalladas se consultan en las guías de cada fase.

🔎 **Consulta adicional:** [Requisitos y tablas](docs/mf0489/revision-requisitos.md) · [Incidencias y soluciones](docs/mf0489/incidencias.md)

## 🛠️ Repetir las tareas

Sigue el [orden de despliegue](docs/mf0489/guia-despliegue.md). El [índice de scripts](scripts/README.md) distingue la preparación inicial de los [scripts de PF89](scripts/pf89/README.md): crear CA y CSR, firmar, verificar y comprobar HTTPS. Cada uno indica si se utiliza en Kali o REWIND.

Para generar claves nuevas utiliza una copia nueva del laboratorio. Las [pruebas de los scripts](docs/mf0489/evidencias/scripts/README.md) indican qué se ejecutó y con qué alcance.

## 🧪 Evidencias de PF89

Los resultados se conservan en archivos de texto con un índice por fase. Una evidencia muestra lo observado; la guía explica su significado y sus límites.

| Fase | Evidencias | Qué permiten comprobar |
|---|---|---|
| 2 · PKI | [CA y certificados](docs/mf0489/evidencias/fase2/README.md) | Creación, CSR, firma y verificación |
| 3 · HTTPS | [Pruebas de HTTPS](docs/mf0489/evidencias/fase3/README.md) | Respaldo previo, conexión desde Kali y negociación TLS |
| 4 · Auditoría | [TLS, Suricata y correlación](docs/mf0489/evidencias/fase4/README.md) | Captura HTTP/HTTPS, regla propia y relación entre alertas y logs |
| 5 · Continuidad | [Recuperación y arranque](docs/mf0489/evidencias/fase5/README.md) | Importación SQL, persistencia, arranque y revisión local de HTTPS |

## 📼 Reto final: PF90

La ruta principal comienza en la web, continúa con una cuenta limitada de Ubuntu y termina con una revisión de permisos y privilegios. También se puede empezar por DNS, FTP o un archivo de versiones Git. Las cuatro entradas permiten combinar caminos y llegar a las mismas dos banderas. La versión original de una sola ruta se conserva aparte.

El [resumen de PF90](docs/mf0490/README.md) explica el diseño y el alcance de las pruebas locales y en TryHackMe. El [código del sitio WordPress](config/wordpress/README.md) documenta sus seis páginas, carteles y animación. La [ficha para jugadores](docs/mf0490/FICHA_JUGADOR.md) presenta el objetivo sin revelar la solución. El [dossier docente de PF90](docs/mf0490/DOSSIER_DOCENTE.md) documenta el recorrido y las pruebas; **contiene spoilers**.

La [prueba de arranque en TryHackMe](docs/mf0490/arranque-thm.md) incluye el script y el SHA-256 de la OVA cargada. Las [capturas y resultados de la Room](docs/mf0490/prueba-thm.md) muestran la web y las rutas comprobadas desde Kali. La OVA permanece fuera de GitHub.

La [plantilla de arranque para otras VMs](scripts/pf90/plantilla_arranque_vm/README.md) reúne los archivos y los pasos que pueden adaptar los compañeros.

La OVA se importó como una VM nueva y se comprobó desde Kali hasta las dos banderas.

**Cartelera del videoclub**

<table align="center">
  <tr>
    <td align="center"><img src="config/wordpress/posters/videoclub-contraataca.jpg" width="150" alt="Cartel de El videoclub contraataca"><br><strong>El videoclub contraataca</strong></td>
    <td align="center"><img src="config/wordpress/posters/parque-de-cintas.jpg" width="150" alt="Cartel de Parque de cintas"><br><strong>Parque de cintas</strong></td>
    <td align="center"><img src="config/wordpress/posters/matriz-del-alquiler.jpg" width="150" alt="Cartel de La matriz del alquiler"><br><strong>La matriz del alquiler</strong></td>
  </tr>
  <tr>
    <td align="center"><img src="config/wordpress/posters/vuelta-al-mostrador.jpg" width="150" alt="Cartel de De vuelta al mostrador"><br><strong>De vuelta al mostrador</strong></td>
    <td align="center"><img src="config/wordpress/posters/fantasma-del-pasillo.jpg" width="150" alt="Cartel de El fantasma del pasillo 7"><br><strong>El fantasma del pasillo 7</strong></td>
    <td align="center"><img src="config/wordpress/posters/ultima-copia.jpg" width="150" alt="Cartel de La última copia del cosmos"><br><strong>La última copia del cosmos</strong></td>
  </tr>
</table>

## 🔐 Archivos públicos y privados

El repositorio contiene configuraciones, scripts, certificados públicos, CSR y evidencias revisadas. Las contraseñas, claves privadas, `.env` real, copias de seguridad y archivos OVA quedan fuera. [.env.example](.env.example) muestra las variables necesarias con valores de ejemplo y [.gitignore](.gitignore) define las exclusiones.

Las credenciales se conservan por separado. El material personal de aprendizaje tampoco forma parte de la entrega pública del repositorio.

