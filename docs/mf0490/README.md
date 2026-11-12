# MF0490 — REWIND 1999

Esta fase convierte una copia del videoclub en una máquina de laboratorio con un recorrido desde un servicio visible hasta un usuario limitado de Ubuntu y después hasta root. Se mantienen WordPress, MariaDB, Nginx con HTTPS, OpenSSH y Suricata. Kali se utiliza como cliente para comprobar el funcionamiento.

La ruta recomendada empieza en la web y utiliza una revisión de permisos y `sudo`. Hay tres entradas opcionales más: una consulta DNS, una caja accesible por FTP y un archivo de versiones Git. Tras obtener una cuenta limitada, se puede investigar una de cuatro tareas locales. No hace falta seguirlas todas: una entrada y una escalada completan el recorrido mínimo. La web presenta el videoclub mediante un catálogo ficticio y da pistas visibles para escoger por dónde empezar.

La máquina se preparó sobre VMware con red NAT. Se hicieron tres comprobaciones diferentes: resolución desde Kali, repetición tras reiniciar la VM de desarrollo e importación de la OVA como una VM nueva. En cada caso se comprobó el acceso a las dos banderas sin compartir credenciales administrativas con el jugador. Al arrancar hay que esperar a que MariaDB y WordPress terminen de iniciar antes de consultar la web.

La web de WordPress tiene tres páginas en cada idioma: portada, catálogo con seis películas ficticias y archivo con las cuatro rutas. Las normas aparecen en todas y el selector ES/EN lleva a la página equivalente. Las transiciones CSS de las tarjetas toman como referencia [transitions.dev](https://github.com/Jakubantalik/transitions.dev). La cinta VHS tiene una entrada breve con [GSAP 3.15.1](https://github.com/greensock/GSAP), guardado en la VM para que no dependa de Internet. Los carteles también se sirven desde la VM. El contenido y las pistas siguen visibles sin JavaScript; la preferencia de movimiento reducido desactiva la animación. No se añadió otro servidor web ni una dependencia de red externa.

| Portada | Catálogo | Archivo en inglés |
|---|---|---|
| ![Portada real de WordPress](assets/web-portada.png) | ![Catálogo real con carteles ficticios](assets/web-catalogo.png) | ![Archivo real con las cuatro rutas en inglés](assets/web-archivo-english.png) |

Las capturas proceden de la VM importada y se tomaron desde Kali. En la prueba local, las seis páginas cargaron en escritorio y a 360 px sin desplazamiento horizontal; el selector, los seis carteles, las normas y las cuatro pistas respondieron. Las pistas también se presentan en ambos idiomas en la nota web, DNS, FTP, el paquete Git y las notas de Ubuntu.

La solución exacta, las banderas, las credenciales ficticias del reto y el dossier del creador se conservan fuera del material público. La OVA se mantiene localmente para la revisión docente y no forma parte del repositorio.

La [ficha para jugadores](FICHA_JUGADOR.md) presenta el escenario, objetivo y nombre del laboratorio sin incluir la solución. La versión local de entrega es una copia idéntica.

| Comprobación | Estado local | Límite |
|---|---|---|
| Arranque de Ubuntu, SSH, Suricata y tres contenedores | Comprobado en una importación nueva de la OVA bilingüe | Hay que esperar a que Docker termine de iniciar |
| Seis páginas, cuatro entradas y cuatro escaladas desde Kali | Comprobadas en la nueva importación local; scripts restaurados tras la prueba | No equivale a una prueba en TryHackMe |
| Cuenta independiente de revisión docente | SSH y `sudo` comprobados desde Kali | Credencial entregable solo por canal privado |
| Auditoría de otro equipo y análisis Blue Team | Pendientes | Requieren el ataque cruzado |

Los servicios DNS y FTP adicionales se usan solo para las rutas opcionales y se escuchan en la red NAT del laboratorio. La base de datos sigue sin puerto publicado. La versión de una sola ruta se conserva por separado como respaldo.

La web de PF90 se actualiza en WordPress mediante [aplicar_en_vm.sh](../../config/wordpress/aplicar_en_vm.sh), descrito en la [guía del sitio](../../config/wordpress/README.md). Las pruebas de la OVA, las cuentas y las banderas se documentan por separado, fuera de los archivos públicos. Los scripts de PF88 y PF89 siguen en [scripts](../../scripts/README.md).
