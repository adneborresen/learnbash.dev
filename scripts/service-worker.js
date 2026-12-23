// The service worker (written to /sw.js by scripts/vite-plugin-offline.ts).
// It keeps what was downloaded in this browser, so Linux doesn't have to be
// downloaded again and pages open without a connection.
//   - Files with a hash in their name never change: taken from the cache.
//   - Pages and vm.json: from the network, the saved copy only when offline.
//     A new version of the site is therefore always seen at once.
//   - /api/ and everything else: not touched.
const BUILD = "__BUILD__";
const VM = "learnbash-vm"; // only the current snapshot, it's large
const ASSETS = `learnbash-assets-${BUILD}`;
const PAGES = "learnbash-pages";

self.addEventListener("install", () => self.skipWaiting());

self.addEventListener("activate", (event) => {
  event.waitUntil(
    (async () => {
      const names = await caches.keys();
      await Promise.all(names.filter((n) => n.startsWith("learnbash-assets-") && n !== ASSETS).map((n) => caches.delete(n)));
      await self.clients.claim();
    })(),
  );
});

/** Saves a copy without making the page wait, and without failing it when storage is full. */
function save(event, cacheName, request, response) {
  if (!response.ok || response.type !== "basic" || response.redirected) return;
  const copy = response.clone();
  event.waitUntil(
    (async () => {
      const cache = await caches.open(cacheName);
      if (cacheName === VM) {
        for (const old of await cache.keys()) if (old.url !== request.url) await cache.delete(old);
      }
      await cache.put(request, copy);
    })().catch(() => {}),
  );
}

/** The files are the same for everyone, whatever a "Vary" header says about the request. */
const find = (request) => caches.match(request, { ignoreVary: true });

async function fromCache(event, cacheName) {
  const saved = await find(event.request);
  if (saved) return saved;
  const response = await fetch(event.request);
  save(event, cacheName, event.request, response);
  return response;
}

async function fromNetwork(event) {
  // Without the query and fragment: they don't change the page.
  const key = new Request(new URL(new URL(event.request.url).pathname, self.location.origin));
  try {
    const response = await fetch(event.request);
    save(event, PAGES, key, response);
    return response;
  } catch (error) {
    const saved = await find(key);
    if (saved) return saved;
    if (event.request.mode !== "navigate") throw error;
    return new Response(
      `<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Offline · learnbash.dev</title>
<body style="font:16px/1.5 system-ui,sans-serif;max-width:36em;margin:3em auto;padding:0 1em"><h1>You're offline</h1>
<p>This page isn't saved in this browser yet. Pages you've opened before still work, and so does <a href="/">the course</a> if you've been there.</p></body></html>`,
      { status: 503, headers: { "Content-Type": "text/html; charset=utf-8" } },
    );
  }
}

self.addEventListener("fetch", (event) => {
  const { request } = event;
  const url = new URL(request.url);
  if (request.method !== "GET" || url.origin !== self.location.origin || request.headers.has("range")) return;
  if (url.pathname.startsWith("/vm/state/")) event.respondWith(fromCache(event, VM));
  else if (url.pathname.startsWith("/assets/")) event.respondWith(fromCache(event, ASSETS));
  else if (request.mode === "navigate" || url.pathname === "/vm/vm.json") event.respondWith(fromNetwork(event));
});
