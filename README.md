# REWIND 1999 — Proyecto integrado

**Daniel León Martínez · Individual · Videoclub ficticio**

El proyecto utiliza Ubuntu Server, WordPress y MariaDB en Docker, SSH y Suricata. En PF89 se amplía la infraestructura con una CA de laboratorio externa y Nginx para ofrecer HTTPS. Se conserva la primera entrega como referencia y punto de recuperación.

## Arquitectura de evolución a PF89

![Arquitectura prevista para PF89](docs/mf0489/arquitectura-pf89.svg)

TLS protege la comunicación entre el cliente y Nginx. Nginx envía las peticiones a WordPress por la red interna; WordPress mantiene su comunicación con MariaDB. La CA permanece fuera de la VM del proyecto. La PKI y HTTPS están implantados; las guías incluyen las comprobaciones realizadas desde Kali.

## Documentación de PF89

| Apartado | Contenido |
|---|---|
| [Estado y orden de trabajo](docs/mf0489/README.md) | Qué está preparado y qué se ha comprobado |
| [Fase 1: arquitectura](docs/mf0489/fase1-arquitectura.md) | Componentes, conexiones y límites del cifrado |
| [Fase 2: PKI](docs/mf0489/fase2-pki.md) | CA, clave del servidor, CSR, firma y verificaciones |
| [Fase 3: HTTPS](docs/mf0489/fase3-https-docker.md) | Nginx, Compose y aplicación original |
| [Fase 4: auditoría y monitorización](docs/mf0489/fase4-auditoria-tls-monitorizacion.md) | Protocolos TLS, registros y correlación |
| [Fase 5: entrega](docs/mf0489/fase5-entrega-final.md) | Recuperación, reproducción y última comprobación |
| [Guía de ejecución](docs/mf0489/guia-despliegue.md) | Pasos en orden y dependencias |
| [Informe Markdown](entrega/PF89_REWIND_1999.md) / [PDF](entrega/PF89_REWIND_1999.pdf) | Entrega técnica para revisión |

## Documentación conservada de PF88

- [Servidor y Docker](docs/SERVIDOR_E_INFRAESTRUCTURA_DOCKER.md).
- [Monitorización y línea base](docs/MONITORIZACION_Y_LINEA_BASE.md).
- [Resultados reales](docs/RESULTADOS_REALES.md) e [índice de evidencias](docs/EVIDENCIAS_PF88.md).
- [Informe Markdown](entrega/PF88_REWIND_1999.md) e [informe PDF](entrega/PF88_REWIND_1999.pdf).

Los certificados públicos, configuraciones y evidencias revisadas pueden documentarse. Las claves privadas, contraseñas, .env real, copias de seguridad y VM se conservan fuera del repositorio.
