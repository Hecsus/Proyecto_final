# Guía paso a paso de PF88

Esta guía explica qué hacer, qué esperar y qué demuestra cada paso. Se trabaja únicamente con la VM del proyecto en red NAT.

## Antes de repetir las comprobaciones

Entra en la VM con las credenciales entregadas por separado y ejecuta `ip -br address`. Utiliza la dirección de `ens192` donde esta guía indica `IP_DE_LA_VM`. La IP se obtiene por DHCP y puede cambiar después de apagar la máquina.

## 1. Crear la máquina virtual

Para consultar la VM existente, abre su archivo VMX en VMware y entra con el usuario del laboratorio. No la importes de nuevo.

Para practicar una instalación manual desde cero en otra VM:

1. Descarga la imagen **Server install AMD64** de [Ubuntu Server 22.04.5](https://releases.ubuntu.com/22.04/). Es un archivo ISO de instalación.
2. Crea una nueva VM Ubuntu de 64 bits en VMware; selecciona esa ISO.
3. Asigna 1 vCPU, 2 GB de RAM, disco de 12 GB que crezca según su uso y red NAT. Usa una carpeta nueva para conservar la VM actual.
4. En el instalador elige español y teclado español. Instala Ubuntu Server sobre el disco virtual vacío. Confirma el disco seleccionado antes de aceptar su particionado.
5. Crea `rewind` como usuario y un nombre de equipo propio. Guarda la contraseña solo en tu archivo privado.
6. Marca instalar OpenSSH. No añadas servicios opcionales. Termina, retira la ISO y reinicia.
7. Comprueba `cat /etc/os-release` y `uname -r`. El proyecto utiliza Ubuntu 22.04 con kernel 5.15; elige el arranque normal del instalador, no la variante HWE si ofrece ambas. Si la versión obtenida difiere, revísala con el profesor antes de continuar.

La VM entregada se preparó desde una **imagen cloud OVA** con un archivo de configuración inicial privado (`seed.iso`). Esa OVA no tiene un instalador que pregunte el usuario. La secuencia manual anterior es una alternativa para aprender; las evidencias entregadas pertenecen a la VM cloud existente. El procedimiento exacto de esa importación está conservado con las herramientas privadas.

## 2. Comprobar red, hora, idioma y teclado

```bash
ip -br address
ip route
date
timedatectl
locale
cat /etc/default/keyboard
```

Apunta la interfaz, la IP y la máscara. La IP puede cambiar por DHCP. La zona horaria debe ser `Europe/Madrid`, el idioma `es_ES.UTF-8` y el teclado `es`.

## 3. Preparar y copiar el proyecto

En la consola de Ubuntu, si todavía no instalaste SSH:

```bash
sudo apt update
sudo apt install -y openssh-server git
sudo systemctl enable --now ssh
mkdir -p ~/Proyecto_final
ip -br address
```

Sustituye `IP_DE_LA_VM` por la IP mostrada. Desde PowerShell, copia únicamente los archivos públicos de la carpeta del proyecto:

```powershell
cd D:\Proyecto_Final_PF88
scp -r README.md .gitignore .env.example docker-compose.yml config docker scripts suricata docs entrega rewind@IP_DE_LA_VM:~/Proyecto_final/
```

En una instalación nueva, entra por SSH y prepara el control de versiones:

```bash
cd ~/Proyecto_final
git init
git status
```

El repositorio privado se gestiona desde Windows con la cuenta de GitHub; no se guardan tokens personales dentro de la VM. No copies la carpeta `private` al repositorio.

## 4. Instalar y comprobar SSH

```bash
cd ~/Proyecto_final
bash scripts/01_instalar_ssh.sh
```

Desde PowerShell abre otra sesión:

```powershell
ssh rewind@IP_DE_LA_VM
```

La contraseña está en el archivo privado. En Linux no aparecen asteriscos al escribirla; es normal.

## 5. Instalar Docker y Compose

```bash
cd ~/Proyecto_final
bash scripts/02_instalar_docker.sh
```

Se administra Docker con sudo. Después:

```bash
sudo docker --version
sudo docker compose version
systemctl is-active docker
sudo docker ps
```

## 6. Revisar las variables privadas

El archivo `.env` contiene las contraseñas de MariaDB. No se muestra en capturas y no se sube a GitHub. En la VM existente ya está creado; no lo sobrescribas. En una instalación nueva:

```bash
cd ~/Proyecto_final
cp .env.example .env
chmod 600 .env
nano .env
```

Mantén `MARIADB_DATABASE=wordpress` y `MARIADB_USER=wordpress`; sustituye cada `CAMBIAR_PASSWORD` por una contraseña de laboratorio distinta. Guarda con Ctrl+O, Intro y Ctrl+X. Cambiar `.env` posteriormente no cambia por sí solo las contraseñas de una base de datos ya inicializada. Comprueba que Git lo ignora:

```bash
git check-ignore -v .env
```

`.env.example` sí se publica, pero solo contiene `CAMBIAR_PASSWORD`.

## 7. Validar y arrancar WordPress y MariaDB

```bash
cd ~/Proyecto_final
sudo docker compose config --quiet
sudo docker compose pull
bash scripts/06_arrancar_servicios.sh
sudo docker compose ps
```

Abre en el navegador:

```text
http://IP_DE_LA_VM:8080
```

El script 06 espera la disponibilidad de MariaDB antes de crear WordPress. Usa `healthcheck.sh`, incluido en la imagen oficial, y después comprueba HTTP. `depends_on` por sí solo ordena la creación, pero no demuestra que la base de datos esté lista. En un reinicio del host los servicios arrancan automáticamente y puede existir un breve periodo de espera; comprobar HTTP confirma la disponibilidad final.

La instalación actual ya está completada. Para repetirla desde cero, utiliza unas credenciales exclusivas del laboratorio guardadas fuera del repositorio. El título es `REWIND 1999` y el idioma es español.

## 8. Comprobar redes, volúmenes y puertos

```bash
sudo docker network ls
sudo docker network inspect rewind_frontend
sudo docker network inspect rewind_backend
sudo docker volume ls
sudo ss -tulnp
```

En frontend debe aparecer solo WordPress. En backend deben aparecer WordPress y MariaDB. En el host deben aparecer 22 y 8080. MariaDB usa 3306 internamente, pero no debe aparecer publicado en todas las interfaces de Ubuntu.

## 9. Localizar los registros

```bash
sudo journalctl -u ssh --since today --no-pager
sudo docker logs rewind-wordpress
sudo docker logs rewind-db
sudo docker compose logs --tail=50
```

Los registros web deben incluir IP, hora, método, ruta y código HTTP. Los de MariaDB muestran su arranque y errores, pero no todas las consultas.

## 10. Generar actividad web normal y errónea

Desde PowerShell:

```powershell
curl.exe -s -o NUL -w "HTTP %{http_code}\n" http://IP_DE_LA_VM:8080/
curl.exe -s -o NUL -w "HTTP %{http_code}\n" http://IP_DE_LA_VM:8080/no-existe-pf88
```

En Ubuntu:

```bash
sudo docker logs rewind-wordpress --tail 20
```

Localiza una respuesta correcta y una 404.

## 11. Generar un acceso SSH correcto y otro incorrecto

Realiza un acceso correcto desde PowerShell. Después haz un único intento con una contraseña inventada y detén la prueba. En Ubuntu:

```bash
sudo journalctl -u ssh --since today --no-pager | tail -n 30
```

Busca `Accepted password` y `Failed password`. No uses fuerza bruta.

## 12. Instalar y configurar Suricata

```bash
cd ~/Proyecto_final
bash scripts/03_instalar_suricata.sh
```

El script detecta la interfaz y la IP de la VM, copia `local.rules`, configura `HOME_NET`, valida la sintaxis y arranca el servicio.

Comprueba de nuevo:

```bash
systemctl is-active suricata
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo cat /etc/suricata/rules/local.rules
```

La regla se explica así:

- `alert`: genera una alerta.
- `icmp`: protocolo observado.
- `any any`: cualquier origen.
- `->`: dirección del tráfico.
- `$HOME_NET`: destino protegido.
- `itype:8`: solicitud de ping.
- `msg`: texto de la alerta.
- `sid`: identificador único.
- `rev`: versión de la regla.

## 13. Probar la alerta ICMP

Desde Windows o Kali, dentro de la red del laboratorio:

```powershell
ping IP_DE_LA_VM
```

En Ubuntu:

```bash
sudo tail -n 10 /var/log/suricata/fast.log
sudo tail -n 100 /var/log/suricata/eve.json | jq -c 'select(.event_type=="alert")'
```

Relaciona hora, IP origen, IP destino, mensaje y SID. El ping es una prueba controlada, no un incidente.

## 14. Hacer el reconocimiento autorizado

Desde la VM Kali asignada:

```bash
nmap IP_DE_LA_VM
```

Guarda la salida. Después revisa Suricata y los registros web. No es obligatorio que aparezca una alerta específica de Nmap; sí hay que explicar qué información se obtuvo.

## 15. Comprobar persistencia

Con WordPress ya instalado, anota el título y el número de usuarios. Después:

```bash
bash scripts/05_guardar_registros.sh
sudo docker compose stop
sudo docker compose rm -f
bash scripts/06_arrancar_servicios.sh
```

Vuelve a abrir WordPress y comprueba que la instalación sigue presente. La prueba real conservó un usuario, el título `REWIND 1999` y una respuesta HTTP 200. No uses `docker compose down -v`, porque `-v` elimina los volúmenes.

## 16. Completar la línea base

Comprueba que `docs/MONITORIZACION_Y_LINEA_BASE.md` contiene la tabla obligatoria con estas cuatro columnas: `Acción`, `Fuente`, `Detectada/registrada` e `Información obtenida`. Debe incluir SSH correcto, SSH incorrecto, web válida, web 404, Docker, ping y Nmap. Los datos deben corresponder a las pruebas reales.

## 17. Comprobar teclado y mensaje de arranque

```bash
localectl status
cat /etc/default/keyboard
sysctl kernel.printk
sudo journalctl -k -b --no-pager | grep -i 'idmapped layers'
```

`VC Keymap` y `X11 Layout` deben mostrar `es`. El aviso de OverlayFS puede seguir en el journal porque se conserva como evidencia técnica, pero ya no aparece sobre el prompt de login. En las pruebas realizadas, este aviso no impidió que Docker funcionara.

## 18. Correlacionar Apache y Suricata

Desde PowerShell, crea una petición distinguible:

```powershell
$marca = Get-Date -Format yyyyMMdd-HHmmss
curl.exe -s -o NUL -w "HTTP %{http_code}\n" "http://IP_DE_LA_VM:8080/pf88-correlacion-$marca"
```

En Ubuntu busca esa ruta en ambos registros:

```bash
sudo docker logs rewind-wordpress 2>&1 | grep pf88-correlacion
sudo jq -c 'select(.event_type=="http") | select(.http.url | contains("pf88-correlacion")) | {timestamp,src_ip,dest_ip,dest_port,http}' /var/log/suricata/eve.json
```

Compara ruta, IP, resultado y hora. En E13, Apache escribe UTC (`+0000`) y Suricata CEST (`+0200`). Al convertir las horas a la misma zona, coinciden en el mismo segundo. Si repites la prueba, comprueba la zona horaria indicada en cada registro. No sumes eventos de todo el historial para atribuirlos a un único Nmap. En E15 se filtra `flow.start`, porque Suricata puede escribir el resumen de un flujo más tarde.

## 19. Conservar y limitar los logs

Antes de eliminar o recrear contenedores:

```bash
bash scripts/05_guardar_registros.sh
```

Se exportan logs web/DB, journal de servicios, fast.log y eve.json a `private/registros/FECHA_HORA`. Se genera y comprueba SHA256. Si el servicio sigue escribiendo mientras se copia un log, la última línea puede quedar incompleta. SHA256 comprueba que la copia guardada no ha cambiado; no garantiza que todos los registros se hayan copiado en el mismo instante.

Desde PowerShell, copia fuera de la VM la carpeta creada:

```powershell
scp -r rewind@IP_DE_LA_VM:~/Proyecto_final/private/registros D:\Proyecto_Final_PF88\private\
```

Los logs Docker tienen un límite de 10 MB por archivo y tres archivos por contenedor. No edites sus JSON directamente. Suricata utiliza logrotate y el journal conserva varios arranques. Revisa periódicamente `df -h` y `sudo du -sh /var/log/suricata`. Los logs contienen datos de la actividad: las copias completas permanecen privadas y solo se publican extractos revisados.

## 20. Si cambia la IP de la VM

Comprueba `ip -br address`. Cambia la dirección de acceso SSH y web. En `/etc/suricata/suricata.yaml`, sustituye el antiguo HOME_NET por la IP nueva con `/32`; si cambia la interfaz, actualiza las entradas activas de captura y `/etc/default/suricata`. Valida con `sudo suricata -T -c /etc/suricata/suricata.yaml` antes de reiniciar Suricata y repite un ping externo.

En WordPress, **Ajustes → Generales**, revisa Dirección de WordPress y Dirección del sitio; usa `http://IP_NUEVA:8080`. Si la IP antigua ya impide abrir la administración, guarda primero una copia de la base de datos y actualiza sus dos opciones desde MariaDB. En la VM:

```bash
sudo docker compose exec db mariadb -uwordpress -p wordpress
```

Introduce la contraseña privada y sustituye `IP_NUEVA` por la dirección real antes de ejecutar:

```sql
SELECT option_name, option_value FROM wp_options WHERE option_name IN ('home','siteurl');
UPDATE wp_options SET option_value='http://IP_NUEVA:8080' WHERE option_name IN ('home','siteurl');
SELECT option_name, option_value FROM wp_options WHERE option_name IN ('home','siteurl');
exit;
```

El prefijo de esta instalación es `wp_`. Revisa el prefijo antes de usar esos comandos en otra instalación. Abre la portada y la administración para verificar el cambio. No cambies rutas del host Windows.

## 21. Crear la portada desde WordPress

Accede a `/wp-admin`. En **Páginas → Añadir nueva**, crea «Videoclub REWIND 1999», una introducción y una tabla con título, año, género y estado. Usa tres películas inventadas: La última cinta (1999), Verano en neón (1997) y Órbita de medianoche (1998). Publica la página. En **Ajustes → Lectura**, elige una página estática y selecciona esa página como portada. Esto usa los bloques incluidos en WordPress, sin plugins adicionales.

## 22. Publicar en GitHub

Antes de subir:

```bash
git status
git check-ignore -v .env
git grep -n -i password
```

Añade solo archivos públicos:

```bash
git add README.md .gitignore .env.example docker-compose.yml config docker scripts suricata docs entrega
git commit -m "Documenta pruebas y mejoras verificadas de PF88"
```

El repositorio del proyecto es `https://github.com/Hecsus/Proyecto_final`. Nunca se suben `.env`, credenciales, discos virtuales ni registros sin revisar.
