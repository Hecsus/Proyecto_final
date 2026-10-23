# Comprobaciones de los scripts de reproducción

Estos resultados corresponden a la revisión de los nuevos scripts 07–11. Son adicionales a las evidencias originales de las fases.

| Prueba | Resultado | Evidencia y alcance |
|---|---|---|
| Sintaxis Bash | Correcta en los cinco scripts | [Ensayo aislado](ensayo-aislado.txt) |
| Generación de CA, CSR y firma | Correctas con archivos nuevos | [Ensayo aislado](ensayo-aislado.txt), realizado en una carpeta temporal de Ubuntu |
| Permisos de CA y rechazo de sobrescritura | Correctos | [Ensayo aislado](ensayo-aislado.txt); se comparó la clave antes y después del intento rechazado |
| Cancelar la firma | No se emitió certificado | [Ensayo aislado](ensayo-aislado.txt) |
| Verificación de PKI | Cadena y nombre correctos, rechazo del nombre incorrecto y claves públicas coincidentes | [Ensayo aislado](ensayo-aislado.txt) |
| Comprobación HTTPS desde Kali | HTTP 301; HTTPS 200; TLS 1.2 y 1.3 con Verification OK | [Salida del script 11 desde Kali](https-desde-kali.txt) |

El ensayo de generación utilizó directorios temporales y claves nuevas en Ubuntu para comprobar los scripts sin reemplazar las claves del laboratorio. No equivale a reconstruir las dos VM desde cero. La CA operativa permanece en Kali. Los datos temporales del ensayo se retiraron al finalizar.

La primera comprobación externa agotó el tiempo de espera de la petición HTTPS. Al repetirla se obtuvo el resultado correcto conservado aquí. No se ha demostrado una causa única de aquel tiempo de espera. Antes de repetir las pruebas debe comprobarse que los servicios han terminado de arrancar.

No se ejecutó el script de arranque 06 como parte de este ensayo. Su instalación y prueba completa en el despliegue siguen siendo una tarea independiente.
