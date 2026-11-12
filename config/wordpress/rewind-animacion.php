<?php
/* Las páginas del videoclub comparten el diseño y la animación local. */
function rewind_es_portada() {
    return is_page(7) || is_page(array('english', 'catalogo', 'catalogue', 'archivo', 'archive'));
}
add_filter('body_class', function ($clases) {
    if (rewind_es_portada()) {
        $clases[] = 'rw-page';
    }
    return $clases;
});
add_action('wp_enqueue_scripts', function () {
    if (!is_page(7) && !is_page('english')) {
        return;
    }
    $base = content_url('/uploads/1999/');
    wp_enqueue_script('rewind-gsap', $base . 'gsap.min.js', array(), '3.15.1', array('strategy' => 'defer', 'in_footer' => true));
    wp_enqueue_script('rewind-animacion', $base . 'animacion.js', array('rewind-gsap'), '1.0', array('strategy' => 'defer', 'in_footer' => true));
});
