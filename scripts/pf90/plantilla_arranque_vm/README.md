# Comprobar la IP y los servicios al arrancar una VM

Esta carpeta contiene **un solo script** para Ubuntu Server o Debian con `systemd`. Detecta la interfaz de salida y su IPv4. Después revisa los servicios habituales del proyecto que **ya están habilitados**: SSH, Docker, Suricata, servidor web, base de datos, FTP y DNS. Si alguno todavía no ha arrancado, intenta iniciarlo. Muestra los contenedores Docker y los puertos en escucha.

No contiene datos de ninguna máquina concreta. No instala Docker ni Suricata, no inicia servicios deshabilitados, no abre puertos, no cambia Netplan ni arregla por sí solo la red de TryHackMe. Primero debes tener la VM y sus servicios funcionando.

## Paso 1. Haz una copia de tu VM

Antes de instalar cualquier servicio de arranque, guarda un snapshot o una copia recuperable. Si ya tienes una VM funcionando, comprueba su IP con:

```bash
ip -br address
```

## Paso 2. Copia los dos archivos a tu Ubuntu

Los dos archivos son `instalar_arranque_auto.sh` y este `README.md`. También puedes recibirlos juntos en `plantilla_arranque_vm_para_companeros.tar.gz`.

Si tienes el paquete en Windows, abre PowerShell en la carpeta donde lo guardaste y escribe, cambiando el usuario y la IP por los de **tu** VM:

```powershell
scp .\plantilla_arranque_vm_para_companeros.tar.gz TU_USUARIO@IP_DE_TU_VM:~
```

En Ubuntu, extrae el paquete:

```bash
tar -xzf ~/plantilla_arranque_vm_para_companeros.tar.gz -C ~
cd ~/plantilla_arranque_vm
ls
```

Si copiaste la carpeta por otro método, entra en ella con `cd`. `ls` debe mostrar el script y este README.

## Paso 3. Instálalo con un comando

Desde la carpeta que contiene el script:

```bash
sudo bash instalar_arranque_auto.sh
```

El script se copia a `/usr/local/sbin/`, crea `comprobar-arranque-auto.service` y lo deja habilitado para los siguientes arranques. No tienes que escribir el nombre de la interfaz ni una lista de servicios.

## Paso 4. Mira si ha funcionado

```bash
systemctl status comprobar-arranque-auto.service
journalctl -u comprobar-arranque-auto.service -b --no-pager
```

Busca la IP, los servicios activos y los puertos. `active (exited)` significa que terminó la comprobación. Si aparece `failed`, lee el mensaje del registro: puede faltar la IP o fallar un servicio que ya tenías habilitado.

## Paso 5. Reinicia y prueba desde Kali

```bash
sudo reboot
```

Cuando Ubuntu vuelva a arrancar, repite `systemctl status` y `journalctl`. Desde Kali u otra máquina **autorizada** del laboratorio, usa la IP nueva de tu Ubuntu y solo los puertos de tu proyecto:

```bash
nmap -Pn -p 22,80,443 IP_DE_TU_VM
```

`open` significa que el puerto acepta conexiones. Si sale `filtered`, comprueba la IP, el túnel VPN si usas TryHackMe, la ruta, el firewall y que el servicio escuche. Este script puede iniciar un servicio habilitado, pero no controla el filtrado de la plataforma.

## Si quieres quitarlo

Desde la misma carpeta:

```bash
sudo bash instalar_arranque_auto.sh --desinstalar
```

También puedes ejecutar solo la comprobación, sin instalar nada, con `sudo bash instalar_arranque_auto.sh --comprobar`.

