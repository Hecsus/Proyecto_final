# Configuración

Las configuraciones del host se aplican mediante los scripts de `scripts/`:

- OpenSSH se administra como servicio de Ubuntu.
- Docker Engine y el complemento Compose se instalan en el host.
- Suricata usa `/etc/suricata/suricata.yaml` y la regla pública `suricata/local.rules`.
- Las contraseñas reales se guardan en `.env`, que está excluido de Git; `.env.example` solo contiene valores de ejemplo.

Esta carpeta documenta el propósito de la configuración sin copiar archivos completos de `/etc` ni publicar secretos.

