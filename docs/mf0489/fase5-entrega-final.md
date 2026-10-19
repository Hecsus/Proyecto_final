# Fase 5 — Preparación de entrega y reproducibilidad

**Estado: pendiente.** Esta fase consolida las anteriores. El informe final se redactará con los resultados reales, no con las previsiones de estas guías.

## Última comprobación

| Comprobación solicitada | Estado | Evidencia |
|---|---|---|
| Diagrama definitivo acorde al despliegue | Pendiente | Pendiente |
| Directorio del despliegue real identificado | Pendiente | Pendiente |
| Certificados instalados y permisos revisados | Pendiente | Pendiente |
| Compose y Nginx coherentes y válidos | Pendiente | Pendiente |
| Procedimiento de recuperación revisado | Pendiente | Pendiente |
| Reproducibilidad comprobada en un entorno controlado | Pendiente | Pendiente |
| Claves privadas protegidas | Pendiente | Pendiente |
| .gitignore y contenido publicado revisados | Pendiente | Pendiente |
| HTTPS confiable desde cliente | Pendiente | Pendiente |
| HTTP redirige a HTTPS | Pendiente | Pendiente |
| WordPress y MariaDB funcionales | Pendiente | Pendiente |
| Suricata, alertas y registros disponibles | Pendiente | Pendiente |

## Documentación que hay que completar

- Arquitectura real: cliente, CA externa, servidor, servicios, puertos, redes y terminación TLS.
- PKI: algoritmos, creación, emisión, instalación y pruebas positivas y negativas.
- HTTPS: Compose y Nginx activos, resolución de nombres, funcionamiento de WordPress y datos persistentes.
- Auditoría: protocolos, cipher suites, visibilidad de HTTP/HTTPS, regla propia, alertas y correlación.
- Despliegue y recuperación: cómo generar claves nuevas, desplegar, comprobar y recuperar sin depender de las claves privadas del autor.
- Evidencias legibles con interpretación e incidencias reales con su solución.

El README debe orientar al lector hacia estas guías y diferenciar lo comprobado de lo pendiente. Los certificados públicos y CSR se añadirán cuando existan. No publicar claves privadas, .env real, copias SQL, contraseñas ni exportaciones de la VM.

Mantener PF88 en su carpeta y rama principal como referencia. Los cambios de PF89 se preparan y publican en su rama propia. No se necesita eliminar los recursos anteriores para adoptar la estructura orientativa del profesor.

Cuando se genere el informe final PDF, utilizar el mismo contenido que su Markdown y revisar visualmente diagramas, tablas, capturas y saltos de página. El audio de estudio se mantiene aparte de los documentos de entrega.
