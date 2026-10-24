# Comprobaciones de los scripts de reproducción

Estos resultados corresponden a la revisión de los scripts de reproducción y arranque. Son adicionales a las evidencias originales de las fases.

| Prueba | Resultado | Evidencia y alcance |
|---|---|---|
| Instalación y ejecución completa del script 06 | Correctas con la cuenta rewind; HTTPS 200 con CA y nombre verificados | [Prueba en REWIND](arranque06-completo.txt); contenedores ya arrancados |
| Sintaxis Bash | Correcta en los cinco scripts | [Ensayo aislado](ensayo-aislado.txt) |
| Generación de CA, CSR y firma | Correctas con archivos nuevos | [Ensayo aislado](ensayo-aislado.txt), realizado en una carpeta temporal de Ubuntu |
| Permisos de CA y rechazo de sobrescritura | Correctos | [Ensayo aislado](ensayo-aislado.txt); se comparó la clave antes y después del intento rechazado |
| Cancelar la firma | No se emitió certificado | [Ensayo aislado](ensayo-aislado.txt) |
| Verificación de PKI | Cadena y nombre correctos, rechazo del nombre incorrecto y claves públicas coincidentes | [Ensayo aislado](ensayo-aislado.txt) |
| Comprobación HTTPS desde Kali | HTTP 301; HTTPS 200; TLS 1.2 y 1.3 con Verification OK | [Salida del script 11 desde Kali](https-desde-kali.txt) |

El ensayo de generación utilizó directorios temporales y claves nuevas en Ubuntu para comprobar los scripts sin reemplazar las claves del laboratorio. No equivale a reconstruir las dos VM desde cero. La CA operativa permanece en Kali. Los datos temporales del ensayo se retiraron al finalizar.

La primera comprobación externa agotó el tiempo de espera de la petición HTTPS. Al repetirla se obtuvo el resultado correcto conservado aquí. No se ha demostrado una causa única de aquel tiempo de espera. Antes de repetir las pruebas debe comprobarse que los servicios han terminado de arrancar.

El script 06 se instaló y ejecutó después en el despliegue real de REWIND, conservando una copia del anterior. Se comprobó su SHA256, sintaxis, ejecución completa, servicios, volúmenes y certificado. Los contenedores ya estaban activos: la prueba confirma ese recorrido de ejecución, no un arranque con contenedores detenidos ni una reconstrucción completa de la VM. La salida enlazada conserva los resultados; solo se retiraron los códigos de control de terminal para facilitar la lectura. La salida original permanece en el archivo privado de evidencias.
