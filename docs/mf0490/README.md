# MF0490 — REWIND 1999

Para esta fase preparé una copia del videoclub como máquina de laboratorio. Se mantienen WordPress, MariaDB, Nginx con HTTPS, SSH y Suricata. El objetivo del reto es entrar con una cuenta limitada de Ubuntu, encontrar `user.txt` y después obtener privilegios de administrador para acceder a `root.txt`.

## Recorrido del reto

La ruta recomendada empieza en la web. También hay pistas que se descubren mediante DNS, FTP y un archivo de versiones Git. Cada entrada lleva a una cuenta limitada y permite continuar investigando los permisos del sistema. Las rutas se pueden combinar; no hace falta seguirlas todas para resolver la máquina.

La VM utiliza una red NAT en VMware. DNS y FTP se añadieron para las rutas opcionales; MariaDB sigue accesible únicamente desde WordPress por la red interna de Docker. La versión anterior, con una sola ruta, se conserva por separado.

## La web del videoclub

WordPress tiene una portada, un catálogo y un archivo en español e inglés. El catálogo muestra seis películas ficticias con carteles del proyecto. El archivo presenta las cuatro rutas y las normas aparecen en todas las páginas. El selector de idioma lleva a la página equivalente.

Las transiciones de las tarjetas se inspiraron en [transitions.dev](https://github.com/Jakubantalik/transitions.dev). La animación de la cinta utiliza una copia local de [GSAP](https://github.com/greensock/GSAP), de modo que la web funciona sin conexión a Internet. El contenido y las pistas siguen visibles si no se ejecuta JavaScript.

| Portada | Catálogo | Archivo en inglés |
|---|---|---|
| ![Portada de WordPress](assets/web-portada.png) | ![Catálogo de películas](assets/web-catalogo.png) | ![Archivo del reto en inglés](assets/web-archivo-english.png) |

Las capturas se tomaron desde Kali contra la OVA importada. Se comprobaron las seis páginas en ordenador y móvil, el cambio de idioma, los carteles y los enlaces de las pistas.

La [prueba posterior en TryHackMe](prueba-thm.md) muestra capturas reales de la Room y de la web abierta desde Kali por VPN.

## Comprobaciones en el laboratorio

| Qué se revisó | Resultado |
|---|---|
| Arranque de la OVA en una VM nueva | SSH, Suricata, Docker y los tres contenedores activos |
| Sitio web | Seis páginas, selector ES/EN, seis carteles y pistas accesibles |
| Recorrido desde Kali | Las cuatro entradas llegaron a `user.txt` y las cuatro escaladas a `root.txt`, también en una instancia de THM |
| Cuenta independiente del profesor | Acceso SSH y privilegios `sudo` comprobados |
| OVA corregida e importada | Swap activo, HTTPS 200 tras el arranque, cuatro entradas y cuatro escaladas desde Kali |

Primero se comprobó la OVA en VMware con Kali como cliente. La prueba en THM se documenta por separado. Después de arrancar la VM hay que esperar a que MariaDB y WordPress terminen de iniciarse antes de abrir la web.

### Arranque con 512 MB

La VM reserva 1 GB del disco como memoria de intercambio. Una unidad de `systemd` lo activa antes de Docker; el [script y los pasos](../../scripts/pf90/README.md) permiten repetir la configuración. Se comprobó que el intercambio vuelve a estar activo tras reiniciar. Durante los primeros segundos la web puede responder con un error temporal mientras arrancan MariaDB y WordPress; la comprobación de la portada se repite cuando los tres contenedores están activos.

La nota pública de la trastienda se presenta con codificación UTF-8 para que las pistas en español e inglés se lean correctamente.

Se conservaron las salidas de [arranque, swap y HTTPS](evidencias/arranque-512mb.txt) y de las [pistas comprobadas desde Kali](evidencias/pistas-bilingues-kali.txt). La primera salida se tomó cuando los contenedores ya estaban listos; el primer acceso inmediatamente después del reinicio todavía podía fallar durante el arranque.

La [prueba de importación de la OVA corregida](evidencias/ova-corregida.txt) reúne el manifiesto, recursos, estado de servicios y resultado de las ocho rutas.

## Archivos del proyecto

La [ficha para jugadores](FICHA_JUGADOR.md) presenta el escenario y el objetivo sin revelar la solución. La [guía del sitio](../../config/wordpress/README.md) explica los archivos de la web y cómo aplicarlos a WordPress.

El [dossier docente](DOSSIER_DOCENTE.md) reúne la OVA actual, el recorrido y las pruebas. **Contiene la solución técnica:** los jugadores deben consultarlo después de resolver el reto. Las credenciales y los valores de las banderas se entregan por separado.

**Aviso: contiene spoilers.** [Spoilers — solución de las cuatro rutas](spoilers.md) explica cómo llegar a `user.txt` y `root.txt`. Si vas a resolver la máquina, consulta ese archivo después de intentarlo por tu cuenta.

Las contraseñas literales, claves privadas, valores de las banderas y la OVA se conservan fuera de GitHub.

La [guía de arranque en TryHackMe](arranque-thm.md) explica la corrección aplicada a la VM, cómo adaptarla a otro proyecto y qué resultados se comprobaron en la nueva instancia.

