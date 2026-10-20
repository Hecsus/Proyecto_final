# PF89 — Plan de trabajo de REWIND 1999

Esta carpeta reúne la documentación de las cinco fases de PF89. **PKI y HTTPS están implantados y se han realizado las pruebas técnicas desde Kali.** Los resultados constan en las guías y evidencias. Las evidencias de PF88 conservadas en el proyecto corresponden a la primera entrega.

| Fase | Qué haremos | Cómo lo comprobaremos | Estado |
|---|---|---|---|
| 1. Arquitectura | Incorporar Nginx, TLS, CA externa, redes y observación de Suricata al esquema | Diagrama y explicación coherentes con WordPress/MariaDB | Esquema actualizado |
| 2. PKI | Crear CA externa y clave/CSR del servidor, firmar e instalar certificados | Tabla de confianza con y sin CA, SAN, nombre erróneo, vigencia y claves coincidentes | Ejecutada y verificada |
| 3. HTTPS | Añadir Nginx al Compose existente, redirigir HTTP y conservar datos | nginx -t, Compose, curl con CA, OpenSSL y navegación WordPress | Desplegada y comprobada |
| 4. Auditoría y monitorización | Probar TLS, comparar HTTP/HTTPS y correlacionar IDS con logs de Nginx | Tablas, capturas, regla SYN 443 y alerta real | Pruebas y correlación realizadas |
| 5. Entrega | Consolidar documentación, recuperación y reproducción | Última revisión del sistema y de lo publicado | Recuperación SQL y recreación comprobadas; informe y evidencias disponibles |

## Recorrido realizado y reproducción

1. Conservar PF88 y comprobar la copia PF89: arranque, IP, WordPress, MariaDB, SSH, Suricata y registros. Revisar correcciones anteriores y disponer de respaldo recuperable antes de modificar.
2. Elegir el entorno A para la CA: Linux/WSL o una VM de administración separada. No crear la CA en Ubuntu del videoclub. Reutilizar una máquina de laboratorio adecuada si ya existe.
3. Confirmar el nombre `videoclub.rewind.test` y seguir la fase 2 paso a paso. Usar una carpeta temporal de usuario y proteger las claves con permisos 600.
4. Solo después de verificar la PKI, aplicar la fase 3 al despliegue real. El Compose principal sigue siendo el de partida; no se ha sustituido por una plantilla nueva.
5. Ejecutar las pruebas de fase 4 y completar resultados/evidencias; cerrar la documentación y la reproducción en fase 5.

## Guías

- [Orden de ejecución y recuperación](guia-despliegue.md)

- [Fase 1: arquitectura](fase1-arquitectura.md)
- [Fase 2: PKI y tabla obligatoria](fase2-pki.md)
- [Fase 3: HTTPS con WordPress y Docker](fase3-https-docker.md)
- [Fase 4: auditoría TLS y monitorización](fase4-auditoria-tls-monitorizacion.md)
- [Fase 5: entrega y reproducción](fase5-entrega-final.md)
- [Cambios de requisitos y rúbrica](revision-requisitos.md)
- [Archivos públicos de la PKI](../../pki/README.md)

El material del profesor se consulta como referencia; las guías se adaptan a REWIND 1999 y deben poder explicarse. Los resultados se han completado con las salidas reales conservadas. No ejecutar de nuevo generadores sobre claves existentes. Para repetir desde cero, utilizar una copia nueva y seguir las guías.

Acceso de comprobación elegido: Kali como cliente, con curl --cacert y --resolve. No se ha modificado hosts ni la confianza de certificados de Windows.

En la terminal de REWIND, la cuenta rewind utiliza sudo para Docker; no pertenece al grupo docker. Las guías muestran sudo docker para que las órdenes puedan repetirse con esa cuenta.

- [Incidencias y soluciones reales](incidencias.md).
