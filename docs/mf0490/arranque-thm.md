# Arranque de REWIND en TryHackMe

La OVA final conserva el servicio `rewind-arranque-thm.service`. En cada arranque, el [script](../../scripts/pf90/rewind-arranque-thm.sh) espera hasta dos minutos a que la interfaz principal reciba IPv4. Si sigue sin dirección en el intento 15, vuelve a aplicar Netplan una vez. Cuando hay IPv4 inicia SSH, DNS, FTP, Docker y Suricata, y muestra su estado. La [unidad de systemd](../../config/systemd/rewind-arranque-thm.service) lo ejecuta automáticamente. El script no abre puertos en el firewall ni cambia los puertos de TryHackMe.

## Cómo adaptarlo a otra VM

Este archivo es el **script usado en REWIND**, no una solución universal para cualquier OVA. Antes de copiarlo, identifica la interfaz y los servicios reales de tu máquina:

```bash
ip -br address
ip route
systemctl list-unit-files | grep -E 'ssh|docker|suricata|dnsmasq|vsftpd'
```

Quita del script los servicios que no tengas. Si tu VM no usa Netplan, elimina la línea `netplan apply` y revisa cómo obtiene la IP. Si tu aplicación necesita Docker, comprueba que sus contenedores se inician solos. Conserva una copia o snapshot antes de instalar la unidad.

Desde la carpeta del proyecto, dentro de la VM:

```bash
sudo install -m 755 scripts/pf90/rewind-arranque-thm.sh /usr/local/sbin/rewind-arranque-thm.sh
sudo install -m 644 config/systemd/rewind-arranque-thm.service /etc/systemd/system/rewind-arranque-thm.service
sudo systemctl daemon-reload
sudo systemctl enable --now rewind-arranque-thm.service
systemctl status rewind-arranque-thm.service
```

Reinicia la VM y repite las comprobaciones. Desde **otra máquina de tu laboratorio autorizado**, usa la IP nueva de la VM:

```bash
ip -br address
systemctl is-active ssh docker suricata
sudo ss -tulnp
```

En la máquina cliente:

```bash
nmap -Pn -p 21,22,53,80,443 IP_DE_TU_VM
curl -k -I --max-time 10 --resolve videoclub.rewind.test:443:IP_DE_TU_VM https://videoclub.rewind.test/
```

Sustituye los puertos y el nombre web por los de tu proyecto. Si los puertos siguen `filtered`, comprueba la IP, la ruta de red, el firewall y si el servicio realmente escucha. Este script solo ayuda cuando el fallo está en el arranque o en la obtención de IP de la VM.

## Resultado de esta OVA

Archivo entregado: `REWIND-1999-PF90-ARRANQUE-THM.ova` (conservado fuera de GitHub). SHA-256: `f8ff20d0a3c3440ebb546ded6064732144dd802d8d35289534aaf13896e84089`.

Se importó la OVA como VM nueva en VMware; allí abrió 21, 22, 53, 80 y 443, y la portada respondió HTTPS 200. En esa importación, las cuatro entradas permitieron leer `user.txt`; se comprobó además una escalada hasta `root.txt` por SUID. Después se subió y vinculó a la Room privada. En una primera instancia de TryHackMe, Kali por VPN y AttackBox vieron los cinco puertos `open`; Kali obtuvo HTTPS 200. Tras guardar cambios en la tarea, THM mostró esa Lab Machine apagada. Se iniciaron dos instancias nuevas con otras IP: THM las mostró encendidas, pero Kali obtuvo `filtered` en los cinco puertos y agotó el tiempo al pedir HTTPS. Se reconectó la VPN y se repitió el resultado. La hora gratuita de AttackBox se agotó, así que no pudo repetirse la comparación desde ella. **El arranque en THM sigue siendo intermitente y no se ha completado la prueba de las ocho rutas en la OVA nueva dentro de THM.** El cambio de OVA y un despliegue nuevo ocurrieron juntos, por lo que estas pruebas tampoco demuestran que el script fuese la única causa del primer resultado positivo.

