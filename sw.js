// SisFactura Pro — Service Worker v2.0 (OFFLINE COMPLETO)
const SW_VERSION = 'sisfactura-offline-v2.0';
const CACHE_NAME = SW_VERSION;

const ASSETS_TO_CACHE = [
  './',
  './index.html',
  './manifest.json',
  './icons/icon-192.png',
  './icons/icon-512.png'
];

// Al instalar: cachear TODOS los archivos de la app
self.addEventListener('install', (event) => {
  console.log('[SW] Instalando — cacheando app completa para uso offline');
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      return cache.addAll(ASSETS_TO_CACHE);
    }).then(() => {
      console.log('[SW] Todos los archivos cacheados correctamente');
      return self.skipWaiting();
    })
  );
});

// Al activar: limpiar cachés anteriores
self.addEventListener('activate', (event) => {
  console.log('[SW] Activado — limpiando cachés antiguos');
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames
          .filter(name => name !== CACHE_NAME)
          .map(name => {
            console.log('[SW] Eliminando caché viejo:', name);
            return caches.delete(name);
          })
      );
    }).then(() => clients.claim())
  );
});

// Al hacer fetch: Cache First (offline first)
self.addEventListener('fetch', (event) => {
  event.respondWith(
    caches.match(event.request).then((cachedResponse) => {
      // Si está en caché, devolver desde caché (funciona offline)
      if (cachedResponse) {
        return cachedResponse;
      }
      // Si no está en caché, intentar la red
      return fetch(event.request).then((networkResponse) => {
        // Guardar en caché para uso futuro
        if (networkResponse && networkResponse.status === 200) {
          const responseToCache = networkResponse.clone();
          caches.open(CACHE_NAME).then((cache) => {
            cache.put(event.request, responseToCache);
          });
        }
        return networkResponse;
      }).catch(() => {
        // Sin red y sin caché: para navegación mostrar index.html
        if (event.request.mode === 'navigate') {
          return caches.match('./index.html');
        }
      });
    })
  );
});
