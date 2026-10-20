# Revisión de requisitos de PF89

## Cambios respecto a la preparación inicial

| Apartado | Preparación anterior | Requisito vigente y ajuste |
|---|---|---|
| Fase 1 | Esquema y explicación de HTTPS | Mismo alcance técnico: diseño sin cambiar servicios; se mantiene |
| CA privada | Permiso 440 | Permiso 600, acceso solo del propietario; guía corregida |
| Carpeta inicial del servidor | /etc/certificados, trabajando como root | ~/mf0489 con cuenta habitual; instalación posterior mediante sudo |
| Confianza | Verificación positiva con CA y nombre erróneo | Añadida prueba sin confiar previamente en la CA |
| Tabla de PKI | Columna Resultado | Comprobación, Resultado real, Interpretación; siete filas del enunciado vigente |
| Copia temporal de clave | Conservada restringida | Retirar solo después de verificar instalación, permisos y correspondencia; mantener CSR |
| Nombre DNS | videoclub.rewind.test | Se mantiene: el enunciado aclara .test y la coherencia con SAN |
| Fases posteriores | No revisadas por no estar publicadas entonces | Fases 3–5 y rúbrica ya leídas; preparación incorporada |

Los ajustes se aplicaron antes de la ejecución. Las fases técnicas ya se han comprobado y sus resultados aparecen en las guías y evidencias. La documentación de PF89 se publica en la rama pf89-preparacion, manteniendo PF88 como referencia.

## Rúbrica vigente

| Fase | Aspecto evaluado | Puntos |
|---|---|---|
| 1 | Diagrama actualizado | 0,50 |
| 2 | PKI con OpenSSL | 3,00 |
| 3 | HTTPS real con Nginx y Docker | 4,00 |
| 4 | Auditoría TLS y Suricata | 2,50 |
| Total | | 10,00 |

La fase 5 consolida entrega y reproducibilidad; la tabla de puntuación distribuye los puntos entre las fases 1–4. La mayor parte se obtiene demostrando la PKI y HTTPS reales, con la aplicación y su base de datos funcionando.

## Tablas preparadas

| Tabla | Documento |
|---|---|
| Componentes, redes y comunicaciones | fase1-arquitectura.md |
| Comprobaciones PKI | fase2-pki.md |
| Servicios, redes y puertos antes/después | fase3-https-docker.md |
| Línea base HTTPS | fase4-auditoria-tls-monitorizacion.md |
| Protocolos TLS | fase4-auditoria-tls-monitorizacion.md |
| Comparativa HTTP/HTTPS | fase4-auditoria-tls-monitorizacion.md |
| Correlación Suricata/Nginx | fase4-auditoria-tls-monitorizacion.md |
| Continuidad de medidas de seguridad | fase4-auditoria-tls-monitorizacion.md |
| Última comprobación | fase5-entrega-final.md |

## Aclaraciones del enunciado

- La introducción de fase 3 menciona por error “al finalizar ... Fase 2”; el contenido describe fase 3 y así se organiza aquí.
- Las estructuras de carpetas son orientativas. Conservar recursos reales y los nombres fase1/fase2 ya utilizados, que también aparecen en el ejemplo final.
- No presentar `curl -k` como validación segura, un flow como alerta, ni un SYN como ataque.
- Contrastar los fallos de protocolos obsoletos con la configuración real y las capacidades del cliente.

Referencia de requisitos: [módulo PF89 del campus](https://learn.ironhack.com/cohorts/69c52740f2ce69002b97ad14/courses/ironhack-edu:cybersecurity-soc:cohort-B2G-CYFT-20260416-ES/modules/module_22_mf0489-semana-3).
