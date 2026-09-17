# Configuración del host

`00-pf88-ssh.conf` establece `PermitRootLogin no`. El script de instalación lo copia a `/etc/ssh/sshd_config.d/00-pf88.conf`, valida con `sshd -t` y recarga SSH. La administración se realiza con un usuario normal y sudo.

Docker Compose contiene redes, volúmenes y límites de logs. Las contraseñas pertenecen únicamente al `.env` privado.
