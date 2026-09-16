# Guía paso a paso de PF88

Esta guía explica qué hacer, qué esperar y qué demuestra cada paso. Se trabaja únicamente con la VM del proyecto en red NAT.

## Antes de repetir las comprobaciones

Entra en la VM con las credenciales entregadas por separado y ejecuta `ip -br address`. Utiliza la dirección de `ens192` donde esta guía indica `IP_DE_LA_VM`. La IP se obtiene por DHCP y puede cambiar después de apagar la máquina.

## 1. Crear la máquina virtual

1. Abre VMware Workstation.
2. Importa la imagen oficial de Ubuntu Server 22.04.
3. Usa el nombre `REWIND-PF88-LIMPIO`.
4. Configura 1 procesador, 2 GB de RAM, 12 GB de disco máximo y red NAT.
5. Crea un usuario normal y guarda sus credenciales fuera del repositorio.
6. No ejecutes `apt upgrade`; para esta entrega se utilizó `apt update` y se conservó el kernel admitido.

Comprueba:

```bash
cat /etc/os-release
uname -r
uname -m
```

Anota la salida real y toma la captura E01.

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

## 3. Preparar el proyecto

En Ubuntu:

```bash
mkdir -p ~/Proyecto_final/{config,docker,docs/evidencias/PF88,scripts,suricata}
cd ~/Proyecto_final
git init
git status
```

Los archivos de esta carpeta de Windows se copiarán después a `~/Proyecto_final`.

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

Cierra la sesión SSH y vuelve a entrar para que se aplique el grupo `docker`. Después:

```bash
docker --version
docker compose version
systemctl is-active docker
docker ps
```

## 6. Revisar las variables privadas

El archivo `.env` contiene las contraseñas de MariaDB. No se muestra en capturas y no se sube a GitHub. El archivo real ya está creado en la carpeta local del proyecto. Comprueba que Git lo ignora:

```bash
git check-ignore -v .env
```

`.env.example` sí se publica, pero solo contiene `CAMBIAR_PASSWORD`.

## 7. Validar y arrancar WordPress y MariaDB

```bash
cd ~/Proyecto_final
docker compose config
docker compose pull
docker compose up -d
docker compose ps
```

Abre en el navegador:

```text
http://IP_DE_LA_VM:8080
```

La instalación actual ya está completada. Para repetirla desde cero, utiliza unas credenciales exclusivas del laboratorio guardadas fuera del repositorio. El título es `REWIND 1999` y el idioma es español.

## 8. Comprobar redes, volúmenes y puertos

```bash
docker network ls
docker network inspect rewind_frontend
docker network inspect rewind_backend
docker volume ls
sudo ss -tulnp
```

En frontend debe aparecer solo WordPress. En backend deben aparecer WordPress y MariaDB. En el host deben aparecer 22 y 8080. MariaDB usa 3306 internamente, pero no debe aparecer publicado en todas las interfaces de Ubuntu.

## 9. Localizar los registros

```bash
sudo journalctl -u ssh --since today --no-pager
docker logs rewind-wordpress
docker logs rewind-db
docker compose logs --tail=50
```

Los registros web deben incluir IP, hora, método, ruta y código HTTP. Los de MariaDB muestran su arranque y errores, pero no todas las consultas.

## 10. Generar actividad web normal y errónea

Desde PowerShell:

```powershell
curl.exe -I http://IP_DE_LA_VM:8080/
curl.exe -I http://IP_DE_LA_VM:8080/no-existe-pf88
```

En Ubuntu:

```bash
docker logs rewind-wordpress --tail 20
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
docker compose stop
docker compose rm -f
docker compose up -d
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

`VC Keymap` y `X11 Layout` deben mostrar `es`. El aviso de OverlayFS puede seguir en el journal porque se conserva como evidencia técnica, pero ya no aparece sobre el prompt de login. Es un aviso de una función opcional y no impide que Docker funcione.

## 18. Publicar en GitHub

Antes de subir:

```bash
git status
git check-ignore -v .env
git grep -n -i password
```

Añade solo archivos públicos:

```bash
git add README.md .gitignore .env.example docker-compose.yml scripts suricata docs
git commit -m "Crea infraestructura inicial PF88"
```

El repositorio del proyecto es `https://github.com/Hecsus/Proyecto_final`. Nunca se suben `.env`, credenciales, discos virtuales ni registros sin revisar.
