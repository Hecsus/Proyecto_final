# Guía de ejecución por orden

**Guía de reproducción del despliegue comprobado.** Leer cada guía y ejecutar en el entorno que indica. Los comandos se adaptarán a IP y cuentas comprobadas; no usar como IP actual la de las capturas históricas de PF88.

| Paso | Dónde | Qué comprobar antes de seguir |
|---|---|---|
| 1. Verificar base recuperable y copia PF89 | VMware y Ubuntu copiado | Copia independiente, arranque, servicios, logs y respaldo disponibles |
| 2. Identificar entorno externo de CA | Kali, separada de REWIND | OpenSSL, almacenamiento protegido e independencia de la futura VM CTF |
| 3. Revisar arquitectura | Documentación | Redes existentes, WordPress Apache interno 80 y CA externa |
| 4. Ejecutar PKI | Entornos A y B según fase2-pki.md | Tabla completa con confianza correcta/incorrecta y archivos instalados |
| 5. Adaptar Compose y activar Nginx | Despliegue real de Ubuntu PF89 | Configuración válida, certificados montados, WordPress/MariaDB conservados |
| 6. Probar HTTPS | Cliente separado del laboratorio | Nombre y CA verificados, redirección y aplicación funcional |
| 7. Auditar TLS y monitorizar | Cliente y Ubuntu, según fase4 | Tablas, alerta real, log Nginx y correlación de la misma prueba |
| 8. Cerrar entrega | Documentación y repositorio | Coherencia entre configuración instalada, resultados y publicación |

## Recuperación prevista

Antes de modificar redes, Compose o URL de WordPress, guardar configuración y un respaldo consistente de datos/volúmenes. Si falla el cambio, conservar el mensaje y los registros, volver a la configuración guardada y recuperar la base de datos si se modificaron sus URL. Comprobar entonces WordPress y sus datos. No eliminar volúmenes para corregir un fallo de configuración. El respaldo utilizado y el alcance del ensayo constan en la [prueba de recuperación SQL y continuidad](evidencias/fase5/PF89-F5-recuperacion-continuidad.txt).

PF88 es un punto de partida conservado. En PF89 se ha comprobado una restauración SQL en una base temporal y la recreación de contenedores. No se ha realizado una restauración completa de la VM; no confundir estos alcances.

Las guías de [PKI](fase2-pki.md), [HTTPS](fase3-https-docker.md), [auditoría](fase4-auditoria-tls-monitorizacion.md) y [entrega](fase5-entrega-final.md) contienen los detalles de cada bloque. Las claves nuevas se generan en su entorno correspondiente y nunca se descargan desde GitHub.
