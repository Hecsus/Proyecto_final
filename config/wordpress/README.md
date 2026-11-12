# Sitio del videoclub en WordPress

Estos archivos reproducen el sitio REWIND 1999 dentro del WordPress de la VM. Hay tres páginas en cada idioma: `portada*.html` presenta el videoclub, `catalogo*.html` muestra seis películas ficticias con carteles y `archivo*.html` contiene las cuatro rutas del reto. Las normas aparecen en todas. El selector ES/EN enlaza las versiones equivalentes de cada página. `estilo.css` define la apariencia; `animacion.js` anima la cinta VHS de la portada. El archivo local `gsap.min.js` permite que funcione sin Internet. Su origen y licencia están en [TERCEROS.md](TERCEROS.md).

Los seis archivos HTML son fragmentos para WordPress; abiertos directamente se ven sin diseño. En la copia de trabajo local hay vistas completas de las tres páginas en ambos idiomas dentro de `version_entrega_rutas/web_nueva/`. Esa carpeta privada no se incluye en el repositorio. La web real está dentro de la VM.

WordPress elimina las etiquetas `<script>` insertadas en el contenido. Por eso `rewind-animacion.php` carga los dos archivos JavaScript únicamente en las dos portadas y añade una clase de diseño a las seis páginas. El cambio de idioma es un enlace normal de WordPress y no necesita JavaScript. La información y los enlaces siguen visibles si falla la animación o si el navegador pide movimiento reducido.

Para repetir el montaje en **una copia de laboratorio**:

1. Comprueba que MariaDB, WordPress y Nginx estén en marcha con `docker compose ps`.
2. Copia a `/tmp/` de Ubuntu los seis HTML, `estilo.css`, `gsap.min.js`, `animacion.js`, `rewind-animacion.php`, `actualizar_portada.php` y `aplicar_en_vm.sh`. Copia los seis carteles JPG a `/tmp/posters/`.
3. Ejecuta `sudo bash /tmp/aplicar_en_vm.sh`. El script guarda el contenido anterior de las páginas existentes y del CSS en `/tmp/rewind-web-respaldo/` dentro del contenedor. Copia ese respaldo fuera si necesitas conservarlo antes de recrear WordPress.
4. Desde Kali, comprueba las tres páginas y el selector ES/EN. La página inglesa principal es `https://videoclub.rewind.test/?pagename=english`. Comprueba los enlaces de las pistas y que las seis imágenes responden con HTTP 200. Revisa después que los servicios y las rutas del reto siguen disponibles.

El script no instala WordPress ni crea las vulnerabilidades. La infraestructura se despliega con el [Compose principal](../../docker-compose.yml). No publiques una OVA nueva sin repetir la prueba de importación y las dos etapas del reto.
