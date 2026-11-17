# PF90: arranque con memoria limitada

La VM final dispone de 512 MB de RAM. El archivo `/swapfile` reserva 1 GB de disco para que el sistema pueda continuar cuando la memoria se llena. El [script de activación](activar_swap.sh) comprueba si ya está activo y, si hace falta, lo activa. La [unidad de systemd](../../config/systemd/rewind-swap.service) lo ejecuta durante el arranque, antes de Docker.

En la VM, el procedimiento es:

```bash
sudo install -m 755 scripts/pf90/activar_swap.sh /usr/local/sbin/rewind-activar-swap.sh
sudo install -m 644 config/systemd/rewind-swap.service /etc/systemd/system/rewind-swap.service
sudo systemctl daemon-reload
sudo systemctl enable --now rewind-swap.service
systemctl is-active rewind-swap.service
swapon --show
```

`systemctl is-active` debe indicar `active` y `swapon --show` debe mostrar `/swapfile`. La configuración se comprobó otra vez después de reiniciar la VM. El intercambio ayuda a arrancar con poca RAM, aunque el acceso puede ser más lento que con más memoria. No sustituye la comprobación de WordPress, MariaDB y los registros.
