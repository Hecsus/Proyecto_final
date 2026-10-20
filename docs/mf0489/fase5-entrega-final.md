# Fase 5 — Preparación de entrega y reproducibilidad

**Estado: comprobaciones técnicas realizadas y documentación disponible en la rama pf89-preparacion.** Se conservan los resultados reales de recuperación y continuidad.

## Última comprobación

| Comprobación solicitada | Estado | Evidencia |
|---|---|---|
| Diagrama definitivo acorde al despliegue | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| Directorio del despliegue real identificado | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| Certificados instalados y permisos revisados | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| Compose y Nginx coherentes y válidos | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| Procedimiento de recuperación revisado | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| Reproducibilidad comprobada en un entorno controlado | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| Claves privadas protegidas | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| .gitignore y cambios revisados | Revisados antes de publicar | Secretos, VM y material privado excluidos |
| HTTPS confiable desde cliente | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| HTTP redirige a HTTPS | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| WordPress y MariaDB funcionales | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |
| Suricata, alertas y registros disponibles | Comprobado en laboratorio | Guías y evidencias de fases 2–5 |

## Documentación que hay que completar

- Arquitectura real: cliente, CA externa, servidor, servicios, puertos, redes y terminación TLS.
- PKI: algoritmos, creación, emisión, instalación y pruebas positivas y negativas.
- HTTPS: Compose y Nginx activos, resolución de nombres, funcionamiento de WordPress y datos persistentes.
- Auditoría: protocolos, cipher suites, visibilidad de HTTP/HTTPS, regla propia, alertas y correlación.
- Despliegue y recuperación: cómo generar claves nuevas, desplegar, comprobar y recuperar sin depender de las claves privadas del autor.
- Evidencias legibles con interpretación e incidencias reales con su solución.

El README orienta al lector hacia estas guías y diferencia lo comprobado de lo pendiente. Los certificados públicos y la CSR están en pki/. No publicar claves privadas, .env real, copias SQL, contraseñas ni exportaciones de la VM.

Mantener PF88 en su carpeta y rama principal como referencia. Los cambios de PF89 se preparan y publican en su rama propia. No se necesita eliminar los recursos anteriores para adoptar la estructura orientativa del profesor.

Cuando se genere el informe final PDF, utilizar el mismo contenido que su Markdown y revisar visualmente diagramas, tablas, capturas y saltos de página. El audio de estudio se mantiene aparte de los documentos de entrega.

## Recuperación y reproducción comprobadas

El respaldo SQL previo a HTTPS se importó en una base temporal llamada pf89_verificacion_restore dentro de MariaDB, sin sustituir la base activa. Se comprobaron 12 tablas recuperadas, frente a 12 en la base activa; se consultaron los 5 registros de wp_posts y las opciones home/siteurl anteriores. Después se retiró la base temporal. Esta prueba comprueba la importación y consulta del respaldo SQL; no se presenta como una recuperación completa de una VM desde cero.

Se recrearon los contenedores WordPress y Nginx mediante el Compose y se comprobó nginx -t, HTTPS200 y los servicios SSH/Docker/Suricata activos. Los volúmenes mantienen sus nombres y datos. El archivo WordPress de respaldo se generó y se comprobó su hash; no se sustituyó la instalación activa con ese archivo durante el ensayo.

El punto VMware PF89-base-antes-PKI se creó correctamente y aparece en listSnapshots. No se realizó una reversión a ese punto durante esta comprobación.

[Resultado real de recuperación y continuidad](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt). El repositorio contiene configuraciones y evidencias; las copias de seguridad con datos y las claves privadas permanecen en el laboratorio.

También se reinició REWIND y se comprobó red, servicios y HTTPS200. [Salida del arranque limpio](evidencias/fase5/PF89-F5-arranque-limpio.txt).
