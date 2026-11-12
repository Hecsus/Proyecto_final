<?php
/* Ejecutar dentro del contenedor WordPress de la copia del laboratorio. */
require '/var/www/html/wp-load.php';

$carpeta = '/tmp/rewind-web-nueva';
$paginas = array(
    'inicio-es' => array('archivo' => 'portada.html', 'id' => 7, 'titulo' => 'REWIND 1999'),
    'inicio-en' => array('archivo' => 'portada_en.html', 'slug' => 'english', 'titulo' => 'REWIND 1999 in English'),
    'catalogo-es' => array('archivo' => 'catalogo.html', 'slug' => 'catalogo', 'titulo' => 'Catálogo — REWIND 1999'),
    'catalogo-en' => array('archivo' => 'catalogo_en.html', 'slug' => 'catalogue', 'titulo' => 'Catalogue — REWIND 1999'),
    'archivo-es' => array('archivo' => 'archivo.html', 'slug' => 'archivo', 'titulo' => 'Archivo — REWIND 1999'),
    'archivo-en' => array('archivo' => 'archivo_en.html', 'slug' => 'archive', 'titulo' => 'Archive — REWIND 1999'),
);
$pagina_principal = get_post(7);
if (!$pagina_principal || $pagina_principal->post_status !== 'publish') {
    fwrite(STDERR, "No se encontró la página principal publicada.\n");
    exit(1);
}
foreach ($paginas as $nombre => &$datos) {
    $datos['html'] = file_get_contents($carpeta . '/' . $datos['archivo']);
    if (!$datos['html'] || strpos($datos['html'], 'rw-languages') === false || strpos($datos['html'], 'id="normas"') === false) {
        fwrite(STDERR, "Falta el contenido, el selector o las normas en $nombre.\n");
        exit(1);
    }
    if (isset($datos['slug'])) {
        $datos['anterior'] = get_page_by_path($datos['slug'], OBJECT, 'page');
    } else {
        $datos['anterior'] = $pagina_principal;
    }
}
unset($datos);
foreach (array('archivo-es', 'archivo-en') as $nombre) {
    $html = $paginas[$nombre]['html'];
    foreach (array('notas-trastienda.txt', 'hemeroteca-1999.bundle', 'rewind.test', 'FTP') as $pista) {
        if (strpos($html, $pista) === false) {
            fwrite(STDERR, "Falta la pista $pista en $nombre.\n");
            exit(1);
        }
    }
}
$css = file_get_contents($carpeta . '/estilo.css');
if (!$css) {
    fwrite(STDERR, "Falta el estilo.\n");
    exit(1);
}

$directorio = '/var/www/html/wp-content/uploads/1999';
$recursos = array('gsap.min.js', 'animacion.js');
foreach (array('videoclub-contraataca.jpg', 'parque-de-cintas.jpg', 'matriz-del-alquiler.jpg', 'vuelta-al-mostrador.jpg', 'fantasma-del-pasillo.jpg', 'ultima-copia.jpg') as $poster) {
    $recursos[] = 'posters/' . $poster;
}
foreach ($recursos as $recurso) {
    $origen = $carpeta . '/' . $recurso;
    $destino = $directorio . '/' . $recurso;
    if (!is_file($origen) || !is_file($destino) || hash_file('sha256', $origen) !== hash_file('sha256', $destino)) {
        fwrite(STDERR, "Falta o no coincide el recurso $recurso.\n");
        exit(1);
    }
}

$antes_css = wp_get_custom_css();
$inicio = '/* REWIND 1999 PORTADA: INICIO */';
$fin = '/* REWIND 1999 PORTADA: FIN */';
$patron = '/' . preg_quote($inicio, '/') . '.*?' . preg_quote($fin, '/') . '/s';
$css_sin_rewind = trim((string) preg_replace($patron, '', $antes_css));
$css_nuevo = $css_sin_rewind . "\n\n" . $inicio . "\n" . $css . "\n" . $fin;

$respaldo = '/tmp/rewind-web-respaldo';
if (!is_dir($respaldo) && !mkdir($respaldo, 0700)) {
    fwrite(STDERR, "No se pudo crear el respaldo.\n");
    exit(1);
}
if (!file_exists($respaldo . '/css_antes_tres_paginas.css') && file_put_contents($respaldo . '/css_antes_tres_paginas.css', $antes_css) === false) {
    fwrite(STDERR, "No se pudo guardar el CSS anterior.\n");
    exit(1);
}
foreach ($paginas as $nombre => $datos) {
    if ($datos['anterior'] && !file_exists($respaldo . '/' . $nombre . '.html')) {
        if (file_put_contents($respaldo . '/' . $nombre . '.html', $datos['anterior']->post_content) === false) {
            fwrite(STDERR, "No se pudo guardar la página $nombre.\n");
            exit(1);
        }
    }
}

$creadas = array();
$actualizadas = array();
foreach ($paginas as $nombre => &$datos) {
    $contenido = "<!-- wp:html -->\n" . trim($datos['html']) . "\n<!-- /wp:html -->";
    $valores = array('post_type' => 'page', 'post_status' => 'publish', 'post_title' => $datos['titulo'], 'post_content' => $contenido);
    if ($datos['anterior']) {
        $valores['ID'] = $datos['anterior']->ID;
    } else {
        $valores['post_name'] = $datos['slug'];
    }
    $id = wp_insert_post(wp_slash($valores), true);
    if (is_wp_error($id) || !$id) {
        foreach ($actualizadas as $restaurar) {
            wp_update_post(wp_slash(array('ID' => $restaurar['ID'], 'post_content' => $restaurar['contenido'])), true);
        }
        foreach ($creadas as $borrar) {
            wp_delete_post($borrar, true);
        }
        fwrite(STDERR, "No se pudo guardar $nombre. Se restauraron las páginas previas.\n");
        exit(1);
    }
    $datos['id_final'] = $id;
    if ($datos['anterior']) {
        $actualizadas[] = array('ID' => $id, 'contenido' => $datos['anterior']->post_content);
    } else {
        $creadas[] = $id;
    }
}
unset($datos);

$resultado_css = wp_update_custom_css_post($css_nuevo);
if (is_wp_error($resultado_css)) {
    foreach ($actualizadas as $restaurar) {
        wp_update_post(wp_slash(array('ID' => $restaurar['ID'], 'post_content' => $restaurar['contenido'])), true);
    }
    foreach ($creadas as $borrar) {
        wp_delete_post($borrar, true);
    }
    fwrite(STDERR, "No se pudo guardar el estilo. Se restauraron las páginas previas.\n");
    exit(1);
}
foreach ($paginas as $nombre => $datos) {
    clean_post_cache($datos['id_final']);
    echo "$nombre: " . get_permalink($datos['id_final']) . "\n";
}
echo "Seis páginas y el estilo guardados. Respaldo: $respaldo\n";
