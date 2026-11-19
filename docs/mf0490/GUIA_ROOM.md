# REWIND 1999 — guía de la Room

La [Room de TryHackMe](https://tryhackme.com/room/rewind1999elvideoclubthevideostore) presenta estos pasos en español e inglés. La IP de la Lab Machine puede cambiar entre sesiones: utiliza siempre la que muestra TryHackMe. Esta guía explica cómo llegar a la web sin revelar las respuestas.

## Español

Un videoclub ficticio ha recuperado su catálogo. La portada, el catálogo y el archivo guardan pistas para encontrar dos banderas. La trastienda es el comienzo recomendado; también puedes investigar las ondas, el almacén o la hemeroteca.

### 🚀 Cómo entrar en el videoclub — Guía paso a paso

1. Pulsa **Start Lab Machine** en esta tarea. Es el servidor que vas a investigar.
2. Si no usas Kali u otra máquina con VPN de TryHackMe, pulsa **Start AttackBox**. Es el ordenador Linux desde el que harás las pruebas. Espera a que aparezcan su escritorio y la IP de la Lab Machine. La web puede tardar unos minutos más en iniciar.
3. Abre la terminal de la AttackBox o de tu máquina conectada por VPN. Copia el bloque siguiente y sustituye `IP_DE_LA_LAB_MACHINE` por la IP que muestra TryHackMe. La primera línea guarda esa IP; las otras reemplazan cualquier entrada antigua del nombre y comprueban el resultado.

```bash
IP_VM=IP_DE_LA_LAB_MACHINE
sudo sed -i '/videoclub\.rewind\.test/d' /etc/hosts
echo "$IP_VM videoclub.rewind.test" | sudo tee -a /etc/hosts
getent hosts videoclub.rewind.test
```

4. Abre **Firefox en esa misma máquina atacante** y escribe `https://videoclub.rewind.test`. El navegador de tu ordenador personal no está conectado automáticamente a esta red.
5. Firefox puede advertir que no conoce nuestra autoridad certificadora de laboratorio. Verifica que el nombre sea `videoclub.rewind.test`; si aparece el aviso, abre **Advanced** y continúa solo en esta Room.
6. Comprueba que ves la portada. Usa el menú para abrir **Catálogo** y **Archivo**; el botón ES/EN cambia el idioma.

### 🌐 Alternativa: Kali u otra máquina con VPN

También puedes resolver la Room desde tu propio Kali u otro Linux conectado a la VPN de TryHackMe. Comprueba que la VPN esté activa y que la ruta hacia la IP actual de la Lab Machine pase por la interfaz VPN: `ip route get IP_DE_LA_LAB_MACHINE`. Ejecuta en esa máquina los mismos cuatro comandos de `/etc/hosts` que aparecen arriba y abre la web en su propio navegador. No necesitas arrancar AttackBox si usas la VPN. No uses la IP de AttackBox como destino.

### 🧰 Si no abre

Comprueba que la Lab Machine siga encendida y que su IP coincida con la primera línea del bloque. Vuelve a ejecutar los cuatro comandos si TryHackMe le asignó otra IP. `getent hosts` debe mostrar la IP actual. Si Firefox indica *connection timed out*, prueba en la terminal:

```bash
curl -k -I --max-time 10 https://videoclub.rewind.test
```

La opción `-k` se usa aquí únicamente porque el certificado es de laboratorio. Si también hay tiempo de espera en la terminal después de varios minutos de arranque, el problema es de conectividad o del servidor, no del certificado: reinicia el laboratorio desde cero.

### 🎯 Objetivo y pistas

Busca `user.txt` desde una cuenta limitada y `root.txt` después de investigar los permisos. Sigue las pistas de la web y de los servicios de esta máquina; una ruta de entrada y una de escalada bastan, y puedes combinarlas. Introduce el contenido de ambas banderas en las preguntas inferiores. Realiza pruebas solo contra la máquina asignada y conserva sus registros.

---

## English

A fictional video store has reopened. The home page, catalogue and archive contain clues to two flags. The backroom is the recommended starting point; you can also investigate the airwaves, stockroom or archive.

### 🚀 Enter the video store — Step by step

1. Click **Start Lab Machine** in this task. This is the server you will investigate.
2. If you are not using Kali or another machine with the TryHackMe VPN, click **Start AttackBox**. This is the Linux computer you will use for testing. Wait for its desktop and the Lab Machine IP to appear. The website may need a few more minutes to start.
3. Open a terminal in the AttackBox or on your machine connected to the TryHackMe VPN. Copy the block below and replace `LAB_MACHINE_IP` with the IP shown by TryHackMe. It removes any old entry for this name and checks the new one.

```bash
IP_VM=LAB_MACHINE_IP
sudo sed -i '/videoclub\.rewind\.test/d' /etc/hosts
echo "$IP_VM videoclub.rewind.test" | sudo tee -a /etc/hosts
getent hosts videoclub.rewind.test
```

4. Open **Firefox on that same attacker machine** and enter `https://videoclub.rewind.test`. Your personal computer's browser is not automatically connected to this network.
5. Firefox may warn that it does not trust our lab certificate authority. Check the name is `videoclub.rewind.test`; if prompted, choose **Advanced** and continue only in this Room.
6. Check that the home page appears. Use the menu to open **Catalogue** and **Archive**; ES/EN switches the language.

### 🌐 Alternative: Kali or another machine with VPN

You can also solve the Room from your own Kali or another Linux machine connected to the TryHackMe VPN. Check that the VPN is active and that the route to the current Lab Machine IP uses the VPN interface: `ip route get LAB_MACHINE_IP`. Run the same four `/etc/hosts` commands above on that machine, then open the website in its browser. You do not need to start AttackBox when using the VPN. Do not use the AttackBox IP as the target.

### 🧰 If the page does not open

Check that the Lab Machine is on and that its current IP matches the first command. Run the four commands again if the IP changed. `getent hosts` should display that IP. If Firefox says *connection timed out*, run:

```bash
curl -k -I --max-time 10 https://videoclub.rewind.test
```

`-k` is only for this lab certificate. If this also times out after several minutes of booting, the issue is connectivity or the server, rather than the certificate. Restart the lab from the beginning.

### 🎯 Goal and clues

Find `user.txt` through a limited account and `root.txt` after investigating permissions. Follow the clues on this website and its services. One entry path and one privilege escalation are enough, and you may combine paths. Submit both flag contents below. Test only the assigned machine and preserve its logs.

