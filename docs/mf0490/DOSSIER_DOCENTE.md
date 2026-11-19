# REWIND 1999 — dossier docente de PF90

**Autor:** Daniel León Martínez · **Modalidad:** individual  
**Room:** [REWIND 1999 en TryHackMe](https://tryhackme.com/room/rewind1999elvideoclubthevideostore)

Este dossier reúne el diseño, el recorrido y las pruebas de la máquina final. Contiene la solución técnica. Quien quiera resolver el reto sin conocerla debe consultar primero la [ficha de jugador](FICHA_JUGADOR.md) y evitar este documento y [spoilers.md](spoilers.md).

La contraseña de la cuenta docente, las demás credenciales literales, las claves privadas y los valores de las banderas se entregan por un canal separado. No forman parte de GitHub.

## 1. Máquina entregada

| Dato | Valor |
|---|---|
| OVA asociada a la Room | `REWIND-1999-PF90-ARRANQUE-THM.ova` |
| Tamaño | 4.293.502.464 bytes |
| SHA-256 | `f8ff20d0a3c3440ebb546ded6064732144dd802d8d35289534aaf13896e84089` |
| Sistema | Ubuntu Server 22.04.5; 1 vCPU, 512 MB de RAM, disco de 12 GB y red NAT |
| Entrada principal | HTTPS en Nginx y después SSH del anfitrión |
| Aplicación | WordPress y MariaDB en Docker Compose |
| Monitorización | Suricata, registros SSH, web, Docker y sistema |
| Servicios añadidos para el reto | DNS y FTP del anfitrión |

La OVA se conserva fuera de GitHub. El [SHA-256 y el arranque](arranque-thm.md) se documentan junto al script que espera la IP de la VM e inicia los servicios. Ese script no modifica el filtrado de la red de TryHackMe.

## 2. Recorrido principal

| Etapa | Pista o comprobación | Resultado esperado |
|---|---|---|
| Enumeración | Puertos 22, 80 y 443; portada HTTPS y enlaces del videoclub | La web orienta hacia la trastienda |
| Acceso inicial | Nota pública `/wp-content/uploads/1999/notas-trastienda.txt` | Se descubre una cuenta ficticia de SSH |
| Usuario limitado | SSH como `proyeccion` | `id` muestra una cuenta del Ubuntu anfitrión y permite leer `/home/proyeccion/user.txt` |
| Enumeración local | `sudo -l` y permisos de `/opt/rewind/bin/repasar_catalogo.sh` | El grupo puede modificar un script que sudo ejecuta como root |
| Escalada | Ejecución del script autorizado mediante sudo | `id` muestra `uid=0(root)` y se puede leer `/root/root.txt` |

La nota pública contiene la contraseña que necesita el jugador; no es necesario adivinarla. El fallo inicial es exponer una credencial de mantenimiento. La escalada se produce porque una cuenta limitada puede cambiar el contenido de un script ejecutado como root. La [solución paso a paso](spoilers.md) muestra también cómo restaurar los archivos modificados tras una prueba.

En un sistema real se retiraría la nota, se cambiaría la credencial, se impediría que el grupo modificase el script y se revisaría la delegación de sudo. Las dos debilidades se incorporaron de forma intencionada para el laboratorio.

## 3. Rutas alternativas

Las cuatro entradas terminan en cuentas limitadas del anfitrión y en el mismo `user.txt`. Las cuatro escaladas terminan en el mismo `root.txt`. Basta una entrada y una escalada; las rutas se pueden combinar. La [web del videoclub](../../config/wordpress/README.md) presenta la trastienda como camino directo y deja pistas para las demás.

| Entrada | Pista que puede encontrar el jugador | Debilidad |
|---|---|---|
| Trastienda | Cuaderno de mantenimiento enlazado desde la web | Credencial SSH en una nota pública |
| Ondas | Consultas TXT a `rewind.test` y `cabina.rewind.test` | Credencial ficticia expuesta por DNS |
| Almacén | Caja descargable del FTP anónimo | Copia con clave SSH ficticia del reto |
| Hemeroteca | Archivo de versiones enlazado desde la web | Credencial conservada en una rama antigua de Git |

| Escalada | Comprobación que la descubre | Debilidad |
|---|---|---|
| Catálogo | `sudo -l` y `ls -l` | Script modificable ejecutado por sudo como root |
| Inventario | `/etc/cron.d/rewind-inventario` y permisos del script | Tarea de root que ejecuta un archivo modificable |
| Rebobinador | Permisos de `/opt/rewind/legado/rebobinador` | Herramienta antigua con SUID de root |
| Recuperación | Permisos y contenido de `/opt/rewind/backups/recuperacion.conf` | Copia legible con credencial de mantenimiento ficticia |

Los comandos de cada ruta están en [spoilers.md](spoilers.md). Ese archivo no incluye contraseñas literales ni valores de banderas. Las pistas y las credenciales del reto están dentro de la VM.

## 4. Comprobaciones realizadas

Primero se importó la OVA en VMware como una VM nueva y se comprobó desde Kali, sin copiar archivos desde la VM de desarrollo. Después se probó la OVA vinculada a la Room privada de TryHackMe.

| Prueba en THM | Resultado observado |
|---|---|
| Instancia nueva desde Kali por VPN | Puertos 21, 22, 53, 80 y 443 abiertos; HTTPS 200 |
| Web | Portada, catálogo y archivo en ES/EN: seis páginas y seis carteles con respuesta 200 |
| Cuatro entradas | Acceso SSH a cuenta limitada y lectura de `user.txt` |
| Cuatro escaladas | Lectura de `root.txt` con privilegios de root |
| Estado posterior | Scripts restaurados, shell temporal retirada; SSH, Docker y Suricata activos |
| Segunda instancia | Cinco puertos abiertos y navegación visual desde Firefox de Kali |

Las [capturas y la tabla de pruebas](prueba-thm.md) muestran lo observado en THM. La [guía de acceso a la Room](GUIA_ROOM.md) reproduce las instrucciones del jugador. No se probaron las dieciséis combinaciones posibles ni se enviaron las banderas con la cuenta del creador a las preguntas de la Room.

En instancias anteriores se observaron los cinco puertos `filtered` pese a que THM mostraba la VM encendida. Esa situación no apareció en los dos arranques descritos en la tabla. Las pruebas confirman esos arranques concretos; no garantizan que la plataforma vaya a responder siempre igual. La prueba ciega con otro equipo y el análisis posterior de sus registros siguen pendientes.

## 5. Cuenta de revisión y separación de materiales

`profesor_wb` es una cuenta SSH independiente del recorrido. Se comprobó que puede utilizar sudo para revisar el anfitrión. Su contraseña se facilita únicamente por el procedimiento indicado por el profesor; no se publica aquí. La clave privada de la CA de laboratorio permanece fuera de la OVA y de GitHub.

La [documentación de PF88](../EVIDENCIAS_PF88.md) conserva la línea base y la monitorización. Las [guías de PF89](../mf0489/README.md) explican la CA, HTTPS y las pruebas TLS. PF90 se desarrolló sobre una copia de esa infraestructura y mantuvo los servicios de registro para la auditoría posterior.

