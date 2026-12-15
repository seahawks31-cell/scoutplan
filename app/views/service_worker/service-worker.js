// Scoutplan's service worker. Registering one lets browsers offer "Install app" / "Add to
// Home Screen", so Scoutplan opens in its own window with its own icon. It deliberately does
// no caching: every request goes to the network as usual, so pages are never stale.
self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", (event) => event.waitUntil(self.clients.claim()));
