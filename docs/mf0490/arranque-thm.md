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

Se importó la OVA como VM nueva en VMware; allí abrió 21, 22, 53, 80 y 443, y la portada respondió HTTPS 200. Después se subió y vinculó a la Room privada. Algunas instancias de THM mostraron los cinco puertos `filtered` pese a figurar encendidas; en otras, los cinco estuvieron `open`. Por eso no atribuimos el resultado únicamente al script.

En una prueba posterior desde cero, con las VMs locales apagadas, se inició Kali y se conectó mediante el perfil `thm-legacy`. Se arrancó una Lab Machine nueva de la Room y se comprobó desde Kali que los puertos 21, 22, 53, 80 y 443 estaban `open`. La portada y las seis páginas de WordPress en español e inglés respondieron HTTP 200. Las cuatro rutas de entrada permitieron acceder por SSH y leer `user.txt`; las cuatro escaladas permitieron leer `root.txt`. Tras las pruebas, los dos scripts modificados se restauraron, se retiró la shell temporal y SSH, Suricata y Docker seguían activos. Una segunda Lab Machine volvió a mostrar los cinco puertos `open` y la portada HTTPS 200. Firefox de Kali abrió visualmente la portada, el catálogo y el archivo en español e inglés. Las [capturas y la tabla de resultados](prueba-thm.md) documentan ambas pruebas. No se modificó la OVA entre los dos arranques.

