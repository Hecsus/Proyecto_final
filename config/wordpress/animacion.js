(function () {
  'use strict';

  var site = document.getElementById('rewind-1999-site');
  if (!site || !window.gsap) return;

  var motion = window.gsap.matchMedia();
  motion.add('(prefers-reduced-motion: no-preference)', function () {
    var cassette = site.querySelector('.rw-cassette');
    var stickers = site.querySelectorAll('.rw-sticker');
    if (!cassette) return;

    // El contenido ya es visible: si JavaScript no carga, la portada se lee igual.
    var opening = window.gsap.timeline({ defaults: { ease: 'power2.out' } });
    opening.from(cassette, { y: 24, rotation: -14, opacity: 0, duration: 0.65, clearProps: 'all' })
      .from(stickers, { y: 12, opacity: 0, stagger: 0.09, duration: 0.35, clearProps: 'all' }, '-=0.3');
  });
}());
