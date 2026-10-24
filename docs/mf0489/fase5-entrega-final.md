# Fase 5 — Entrega y reproducibilidad

**Estado: comprobaciones técnicas realizadas y documentación disponible en la rama main.** Se conservan los resultados reales de recuperación y continuidad.

## Última comprobación

| Comprobación solicitada | Estado y alcance | Evidencia |
|---|---|---|
| Diagrama definitivo acorde al despliegue | Esquema y configuración documentados | [Arquitectura](fase1-arquitectura.md) y [configuración Nginx](../../nginx/default.conf) |
| Directorio del despliegue real identificado | /home/rewind/Proyecto_final, documentado en la guía | [Despliegue HTTPS](fase3-https-docker.md) |
| Certificados instalados y permisos revisados | Clave root:root 600; certificados root:root 644 | [Instalación y verificación](evidencias/fase2/PF89-F2-instalacion-verificacion.txt) y [arranque](evidencias/fase5/PF89-F5-arranque-limpio.txt) |
| Compose y Nginx válidos | Sintaxis y publicaciones comprobadas | [Configuración](evidencias/fase4/PF89-F4-configuracion-real.txt) y [arranque](evidencias/fase5/PF89-F5-arranque-limpio.txt) |
| Recuperación SQL | Respaldo importado y consultado en base temporal; no sustituye una recuperación completa de la VM | [Prueba de restauración](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt) |
| Recreación y continuidad | WordPress y Nginx recreados; HTTPS 200 y volúmenes conservados | [Resultado de recreación](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt) |
| Clave del servidor protegida | Permiso 600 y montaje de solo lectura | [Permisos](evidencias/fase5/PF89-F5-arranque-limpio.txt) y [montajes](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt) |
| Exclusión de secretos | Reglas de exclusión del repositorio; no es una prueba de ejecución | [.gitignore](../../.gitignore) |
| HTTPS confiable desde cliente | Validación con CA desde Kali | [Pruebas del cliente](evidencias/fase3/PF89-F3-F4-cliente-https-tls.txt) |
| HTTP redirige a HTTPS | Respuesta 301 registrada | [Captura y logs](evidencias/fase4/PF89-F4-captura-correlacion.txt) |
| WordPress y MariaDB | Contenido conservado y SQL recuperable en el ensayo realizado | [Datos y recuperación](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt) |
| Suricata, alertas y registros | SID 1000002 rev2 correlacionado con Nginx | [Alerta y petición](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt) |

## Documentación incluida

- Arquitectura real: cliente, CA externa, servidor, servicios, puertos, redes y terminación TLS.
- PKI: algoritmos, creación, emisión, instalación y pruebas positivas y negativas.
- HTTPS: Compose y Nginx activos, resolución de nombres, funcionamiento de WordPress y datos persistentes.
- Auditoría: protocolos, cipher suites, visibilidad de HTTP/HTTPS, regla propia, alertas y correlación.
- Despliegue y recuperación: cómo generar claves nuevas, desplegar, comprobar y recuperar sin depender de las claves privadas del autor.
- Evidencias legibles con interpretación e incidencias reales con su solución.

El README orienta al lector hacia estas guías y diferencia lo comprobado de lo pendiente. Los certificados públicos y la CSR están en pki/. No publicar claves privadas, .env real, copias SQL, contraseñas ni exportaciones de la VM.

PF88 se conserva en su carpeta independiente y en la rama pf88-entrega. La versión actual de PF89 está publicada en main; la rama pf89 conserva una versión anterior de esa fase. Para consultar los últimos cambios debe utilizarse main. No se necesita eliminar los recursos anteriores para adoptar la estructura orientativa del profesor.

El informe PDF y su Markdown contienen la misma información. Antes de reemplazarlos, comprobar diagramas, tablas y saltos de página. El audio de estudio se mantiene aparte de los documentos de entrega.

## Recuperación y reproducción comprobadas

El respaldo SQL previo a HTTPS se importó en una base temporal llamada pf89_verificacion_restore dentro de MariaDB, sin sustituir la base activa. Se comprobaron 12 tablas recuperadas, frente a 12 en la base activa; se consultaron los 5 registros de wp_posts y las opciones home/siteurl anteriores. Después se retiró la base temporal. Esta prueba comprueba la importación y consulta del respaldo SQL; no se presenta como una recuperación completa de una VM desde cero.

Se recrearon los contenedores WordPress y Nginx mediante el Compose y se comprobó nginx -t, HTTPS200 y los servicios SSH/Docker/Suricata activos. Los volúmenes mantienen sus nombres y datos. El archivo WordPress de respaldo se generó y se comprobó su hash; no se sustituyó la instalación activa con ese archivo durante el ensayo.

El punto VMware PF89-base-antes-PKI se creó correctamente y aparece en listSnapshots. No se realizó una reversión a ese punto durante esta comprobación.

[Resultado real de recuperación y continuidad](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt). El repositorio contiene configuraciones y evidencias; las copias de seguridad con datos y las claves privadas permanecen en el laboratorio.

También se reinició REWIND y se comprobó red, servicios y HTTPS200. [Salida del arranque limpio](evidencias/fase5/PF89-F5-arranque-limpio.txt).


## Revisión posterior del script de arranque

Se instaló y ejecutó el script 06 actualizado desde la cuenta rewind, con sudo para Docker. Terminó con HTTPS 200 y verificación de CA y nombre correcta. Los contenedores ya estaban arrancados; no se presenta como una reconstrucción completa ni como una prueba con contenedores detenidos. [Resultados y alcance](evidencias/scripts/README.md).
