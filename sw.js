// Guarda el juego para que funcione sin internet y lo mantiene al día.
// "Red primero": con internet trae lo último; sin internet usa lo guardado.
const VERSION = 'samu-v3';
const FILES = ['./', './index.html', './manifest.webmanifest',
  './content.js', './samu.js', './aventura.js', './version-pwa.js', './sw-reg.js',
  './diccionario.json', './icon-192.png', './icon-512.png'];
self.addEventListener('install', e => {
  e.waitUntil(caches.open(VERSION).then(c => c.addAll(FILES)));
  self.skipWaiting();
});
self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(k =>
    Promise.all(k.filter(x => x !== VERSION).map(x => caches.delete(x)))));
  self.clients.claim();
});
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  e.respondWith(
    fetch(e.request).then(r => {
      const copy = r.clone();
      caches.open(VERSION).then(c => c.put(e.request, copy));
      return r;
    }).catch(() => caches.match(e.request, { ignoreSearch: true })
      .then(r => r || caches.match('./index.html')))
  );
});
