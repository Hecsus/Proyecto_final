# Prueba de REWIND 1999 en TryHackMe

La Room privada utiliza la OVA `REWIND-1999-PF90-ARRANQUE-THM.ova`. Se comprobó desde Kali conectado a la VPN de TryHackMe. El cliente Kali y la Lab Machine son máquinas distintas; la OVA local de VMware permaneció apagada durante la prueba.

## Arranque y acceso

Se iniciaron dos instancias nuevas de la Lab Machine. En ambas, `nmap` encontró abiertos los puertos 21 (FTP), 22 (SSH), 53 (DNS), 80 (HTTP) y 443 (HTTPS). HTTPS devolvió `HTTP/1.1 200 OK` con el nombre `videoclub.rewind.test`. El nombre se añadió al archivo `hosts` de Kali con la IP que mostraba la Room en cada arranque.

La primera instancia permitió completar las cuatro rutas de entrada y las cuatro formas de obtener privilegios de root. En la segunda se repitieron la conectividad y la navegación visual desde Firefox. Estos resultados no dependen de conocer la IP de antemano: se tomó de la Room cada vez.

| Comprobación en THM | Resultado |
|---|---|
| Trastienda, DNS, FTP e historial Git | Las cuatro entradas llegaron por SSH a una cuenta limitada; `user.txt` era legible |
| Script autorizado por sudo, cron, SUID y recuperación | Las cuatro escaladas permitieron leer `root.txt` |
| Después de las pruebas | Scripts restaurados, shell temporal retirada, SSH, Docker y Suricata activos |
| WordPress | Portada, catálogo y archivo en ES/EN: seis páginas HTTP 200; seis carteles HTTP 200 |

Se verificó la lectura de las banderas sin publicar sus valores. La Room no se marcó como completada con la cuenta del creador durante estas comprobaciones.

## Capturas desde Kali y de la Room

![Cabecera de la Room REWIND 1999 en TryHackMe](evidencias-thm/cabecera-room.png)

![Tarea de la Room con la máquina del laboratorio y AttackBox](evidencias-thm/room-thm.png)

![Portada del videoclub abierta en Firefox de Kali](evidencias-thm/portada-kali.jpg)

| Catálogo | Archivo en español |
|---|---|
| ![Catálogo y carteles abiertos en Kali](evidencias-thm/catalogo-kali.jpg) | ![Cuatro rutas del archivo abiertas en Kali](evidencias-thm/archivo-kali.jpg) |

![Archivo en inglés abierto en Kali](evidencias-thm/archivo-en-kali.jpg)

## Alcance de la conclusión

En despliegues anteriores hubo instancias que figuraban encendidas en THM pero mostraban los puertos `filtered`. El fallo no se reprodujo en los dos arranques descritos aquí. El [script de arranque de la OVA](../../scripts/pf90/rewind-arranque-thm.sh) comprueba la IP y los servicios, pero no modifica el filtrado de la red de THM; por tanto, las pruebas no permiten atribuirle por sí solo la recuperación de conectividad. Si reaparece el problema, se debe registrar la IP asignada, la ruta VPN y el estado de los puertos antes de alterar la OVA.

