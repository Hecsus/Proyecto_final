# Comprobar la red y los servicios al iniciar una VM

Esta carpeta se puede copiar completa a un proyecto de clase. Contiene el script, la unidad de `systemd` y un archivo de configuración de ejemplo. Está pensada para Ubuntu Server con `systemd`; el reintento de Netplan es opcional. No contiene usuarios, contraseñas, IP ni nombres de una VM concreta.

## 1. Comprueba tu VM

Arranca tu Ubuntu y abre una terminal **dentro de la VM**. Mira cómo se llama su interfaz y qué servicios existen:

```bash
ip -br address
ip route
systemctl status ssh
systemctl status docker
```

Si tu proyecto usa otros servicios, compruébalos del mismo modo. Por ejemplo, `systemctl status suricata`. No añadas a la configuración un servicio que no esté instalado.

## 2. Copia esta carpeta a la VM

Puedes colocarla dentro de la carpeta de tu proyecto en Ubuntu. Los cuatro archivos deben quedar juntos. Antes de cambiar el arranque, guarda una copia o snapshot de la VM.

En la terminal, entra en esta carpeta con `cd`. Por ejemplo:

```bash
cd ~/mi-proyecto/plantilla_arranque_vm
ls
```

Debe aparecer `comprobar_arranque.sh`, `comprobar-arranque.service`, `configuracion.example` y `README.md`.

## 3. Elige tus servicios

Instala el archivo de ejemplo y edítalo:

```bash
sudo cp configuracion.example /etc/default/comprobar-arranque
sudo nano /etc/default/comprobar-arranque
```

En `SERVICIOS`, escribe los nombres de los servicios de **tu** VM, por ejemplo `"ssh docker suricata"`. Si tienes una ruta por defecto, deja `INTERFAZ=` vacío; el script la detecta. Si no la tienes, escribe la interfaz vista en `ip -br address`, por ejemplo `INTERFAZ=ens33`. Deja `REINTENTAR_NETPLAN=0` salvo que uses Netplan y hayas comprobado que un segundo `netplan apply` es apropiado en tu VM.

## 4. Instala y activa el arranque

Ejecuta estos comandos desde la misma carpeta:

```bash
sudo install -m 755 comprobar_arranque.sh /usr/local/sbin/comprobar_arranque.sh
sudo install -m 644 comprobar-arranque.service /etc/systemd/system/comprobar-arranque.service
sudo systemctl daemon-reload
sudo systemctl enable --now comprobar-arranque.service
systemctl status comprobar-arranque.service
```

Si aparece `active (exited)`, el script terminó. Si aparece `failed`, lee el motivo:

```bash
journalctl -u comprobar-arranque.service -n 50 --no-pager
```

## 5. Reinicia y prueba desde otra máquina

Reinicia la VM y vuelve a mirar su IP y sus servicios:

```bash
sudo reboot
```

Después de volver a entrar:

```bash
ip -br address
systemctl status comprobar-arranque.service
sudo ss -tulnp
```

Desde Kali, AttackBox u **otra máquina del laboratorio autorizado**, prueba los puertos que realmente use tu proyecto:

```bash
nmap -Pn -p 22,80,443 IP_DE_LA_VM
```

Sustituye `IP_DE_LA_VM` por la IP actual. `open` indica que el puerto acepta conexiones. `filtered` requiere revisar el estado de la VM, la ruta de red, el firewall y el servicio. Este script no abre puertos ni configura TryHackMe; solo espera la IP e inicia los servicios que hayas indicado. Si tu aplicación usa Docker Compose, comprueba también `docker compose ps`.

## 6. Si quieres desactivarlo

```bash
sudo systemctl disable --now comprobar-arranque.service
```

Después puedes retirar los dos archivos instalados y `/etc/default/comprobar-arranque`. La copia original de esta carpeta puede permanecer en tu proyecto.

