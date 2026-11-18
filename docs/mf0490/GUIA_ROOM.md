# REWIND 1999 — texto de la Room

## Español

Un videoclub de barrio ha recuperado su archivo de cintas. Entre la portada, el catálogo y el archivo quedan pistas de cuatro historias. La trastienda es el comienzo más directo; basta encontrar una entrada y una forma de llegar a administrador para conseguir las dos banderas.

### 🚀 Cómo entrar en el videoclub — Guía paso a paso

**1. Inicia el laboratorio.** Pulsa **Start Lab Machine** en esta Room y espera a que aparezca su IP. La **Lab Machine** es el videoclub que investigarás. Si no utilizas Kali con la VPN de TryHackMe, pulsa también **Start AttackBox**: será tu ordenador de pruebas. Espera unos minutos a que el videoclub termine de arrancar y copia la IP de la Lab Machine; puede cambiar en cada sesión.

**2. Configura el nombre de la web.** Abre la terminal de la AttackBox o de tu Kali conectado por VPN. Copia este bloque y sustituye **solo** `IP_DE_LA_LAB_MACHINE` por la IP que muestra la Room, por ejemplo `10.x.x.x`:

```bash
IP_VM=IP_DE_LA_LAB_MACHINE
sudo sed -i '/videoclub\.rewind\.test/d' /etc/hosts
echo "$IP_VM videoclub.rewind.test" | sudo tee -a /etc/hosts
getent hosts videoclub.rewind.test
```

La primera línea guarda la IP de esta sesión. La segunda quita una dirección anterior del videoclub, si la hubiera. La tercera une la IP con el nombre ficticio y la última comprueba el resultado. Debe aparecer **la IP actual** seguida de `videoclub.rewind.test`.

**3. Abre la web.** En esa misma máquina atacante, abre **Firefox** y escribe `https://videoclub.rewind.test` en la barra de direcciones. El navegador de tu PC no tiene por qué estar conectado a la red del laboratorio.

**4. Aviso del certificado.** El HTTPS del videoclub utiliza una autoridad certificadora creada para esta práctica. Firefox puede mostrar una advertencia porque no conoce esa autoridad. Comprueba que sigues en esta Room y que la dirección es exactamente `https://videoclub.rewind.test`. Solo entonces puedes abrir **Advanced** y continuar para este laboratorio. No hagas esto con páginas ajenas.

**5. Comprueba que funciona.** Debes ver la portada y poder abrir **Catálogo** y **Archivo**. Si Firefox muestra *The connection has timed out*, vuelve a comprobar la IP y que la Lab Machine sigue encendida. Ejecuta `getent hosts videoclub.rewind.test` para verificar el nombre. Si todo coincide, espera un poco y prueba `nmap -Pn -p 80,443 "$IP_VM"`. Si ambos puertos aparecen **filtered** o siguen sin responder, el problema está en la conectividad o en la VM; cambiar el archivo `hosts` o aceptar el certificado no lo arreglará. Reinicia el laboratorio desde cero y usa la nueva IP que muestre TryHackMe.

### 🌐 Alternativa: Kali u otra máquina con VPN

También puedes resolver la Room desde Kali u otro Linux conectado a la VPN de TryHackMe. Comprueba `ip route get IP_DE_LA_LAB_MACHINE`: la ruta debe pasar por la interfaz VPN. Ejecuta allí los mismos cuatro comandos de `/etc/hosts` y abre la web en el navegador de esa máquina. No necesitas iniciar AttackBox si usas la VPN. La IP de destino es la de **Lab Machine**, nunca la de AttackBox.

### 🎯 Objetivo y pistas

Encuentra `user.txt` con una cuenta limitada de Ubuntu. Después investiga los permisos del sistema para llegar a `root.txt`. Puedes empezar por la **trastienda**, las **ondas**, el **almacén** o la **hemeroteca** y combinar caminos. La web muestra las pistas; no necesitas adivinar contraseñas ni usar fuerza bruta masiva. Escribe el contenido de las dos banderas en las preguntas de la Room, sin publicarlo.

Prueba solo la máquina asignada. No borres banderas, datos ni registros.

## English

A neighbourhood video store has reopened its tape archive. Clues are hidden across the home page, catalogue and archive. The backroom is the most direct start. One entry route and one way to reach administrator are enough to find both flags.

### 🚀 How to enter the video store — Step by step

**1. Start the lab.** Click **Start Lab Machine** in this Room and wait for its IP address. The **Lab Machine** is the video store you investigate. If you are not using Kali with the TryHackMe VPN, also click **Start AttackBox**: it will be your computer for tests. Give the video store a few minutes to boot and copy the Lab Machine IP; it may change every session.

**2. Set up the website name.** Open a terminal in the AttackBox or in your Kali connected by VPN. Copy this block and replace **only** `LAB_MACHINE_IP` with the IP displayed in the Room, such as `10.x.x.x`:

```bash
IP_VM=LAB_MACHINE_IP
sudo sed -i '/videoclub\.rewind\.test/d' /etc/hosts
echo "$IP_VM videoclub.rewind.test" | sudo tee -a /etc/hosts
getent hosts videoclub.rewind.test
```

The first line stores this session's IP. The second removes any old video store entry. The third connects the IP to the fictional name, and the last checks it. You should see **the current IP** followed by `videoclub.rewind.test`.

**3. Open the website.** On that same attacker machine, open **Firefox** and enter `https://videoclub.rewind.test` in its address bar. Your own computer's browser may not be connected to the lab network.

**4. Certificate warning.** The video store uses an HTTPS certificate signed by a CA created for this lab. Firefox may warn because it does not know that CA. Check that you are in this Room and that the address is exactly `https://videoclub.rewind.test`. Only then open **Advanced** and continue for this lab. Do not do this for unrelated websites.

**5. Check the result.** You should see the home page and be able to open **Catalogue** and **Archive**. If Firefox says *The connection has timed out*, check the IP again and confirm that the Lab Machine is still on. Run `getent hosts videoclub.rewind.test` to check the name. If it matches, wait briefly and run `nmap -Pn -p 80,443 "$IP_VM"`. If both ports show **filtered** or never respond, the issue is with connectivity or the VM; editing `hosts` or accepting the certificate will not fix it. Restart the lab from the beginning and use the new IP shown by TryHackMe.

### 🌐 Alternative: Kali or another machine with VPN

You can also solve the Room from Kali or another Linux machine connected to the TryHackMe VPN. Check `ip route get LAB_MACHINE_IP`: the route must use the VPN interface. Run the same four `/etc/hosts` commands there and open the website in that machine's browser. You do not need AttackBox when using the VPN. The target IP is the **Lab Machine** IP, never the AttackBox IP.

### 🎯 Goal and clues

Find `user.txt` through a limited Ubuntu account. Then investigate local permissions to reach `root.txt`. You can start in the **backroom**, **airwaves**, **stockroom** or **archive** and switch routes. The website contains the clues; you do not need to guess passwords or run a large brute-force attack. Submit the contents of both flags in the Room questions without publishing them.

Test only the assigned machine. Do not delete flags, data or logs.

