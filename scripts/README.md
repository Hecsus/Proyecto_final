# Scripts del laboratorio

🔐 Para crear la CA, generar la CSR, firmar y verificar certificados y comprobar HTTPS, consulta los [scripts específicos de PF89](pf89/README.md). Están separados de los scripts iniciales de instalación.

Ejecutar desde una copia del proyecto dentro de Ubuntu. Leer el script antes de utilizarlo. Las contraseñas se guardan en el .env local, excluido de GitHub.

| Script | Función | Cuándo utilizarlo |
|---|---|---|
| [01_instalar_ssh.sh](01_instalar_ssh.sh) | Instalar y preparar SSH | Preparación inicial de la VM |
| [02_instalar_docker.sh](02_instalar_docker.sh) | Instalar Docker y Compose | Preparación inicial de la VM |
| [03_instalar_suricata.sh](03_instalar_suricata.sh) | Configurar el IDS | Revisar primero interfaz e IP del laboratorio |
| [04_comprobar_pf88.sh](04_comprobar_pf88.sh) | Comprobar la primera entrega, con web en 8080 | Solo PF88; no usar como validación de PF89 |
| [05_guardar_registros.sh](05_guardar_registros.sh) | Conservar registros y verificar sus hashes | Ambas fases; genera material privado que debe revisarse antes de compartir |
| [06_arrancar_servicios.sh](06_arrancar_servicios.sh) | Arrancar MariaDB, WordPress y Nginx y comprobar HTTPS | PF89, después de instalar claves y certificados de fase 2 |

Para el arranque de PF89:

```bash
bash scripts/06_arrancar_servicios.sh
```

Este script espera a que MariaDB acepte conexiones, arranca WordPress y Nginx, valida la configuración de Nginx y solicita la portada HTTPS. Usa el certificado público de la CA y el nombre videoclub.rewind.test. La comprobación local no sustituye las pruebas desde Kali ni la validación de las alertas de Suricata.

No ejecutar `docker compose down -v` como solución a un fallo: elimina los volúmenes y sus datos. Los scripts de instalación se conservan para reproducir la preparación, no para ejecutarlos otra vez sobre una VM ya configurada sin revisar sus cambios.
