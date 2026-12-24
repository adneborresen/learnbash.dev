// The service worker (written to /sw.js by scripts/vite-plugin-offline.ts).
// It keeps what was downloaded in this browser, so Linux doesn't have to be
// downloaded again and pages open without a connection.
//   - Files with a hash in their name never change: taken from the cache.
//   - Pages and vm.json: from the network, the saved copy only when offline.
//     A new version of the site is therefore always seen at once.
//   - /api/ and everything else: not touched.
// A page only works with the files of its own version of the site, so both are
// kept per version ("build"): the present one, and the one that was saved as a
// whole on /progress/ (src/site/offline.ts), until it's saved there again.
const BUILD = "__BUILD__";
const VM = "learnbash-vm"; // snapshots are large: only the current one, and the one of the saved copy
const ASSETS = `learnbash-assets-${BUILD}`;
const PAGES = `learnbash-pages-${BUILD}`;
const SAVED = "learnbash-saved";
// The pages of the saved copy are in a cache of their own ("learnbash-copy-…"), which
// this worker only reads: until a new version of the worker takes over, the present
// one gets pages of the new site, and those need files that the copy doesn't have.

self.addEventListener("install", () => self.skipWaiting());

/** The list of what is in the saved copy (see scripts/vite-plugin-offline.ts); undefined if there is none. */
const savedCopy = async () => (await caches.match("/offline.json", { cacheName: SAVED }))?.json();

self.addEventListener("activate", (event) => {
  event.waitUntil(
    (async () => {
      const keep = [BUILD, (await savedCopy())?.build];
      const old = (name) => /^learnbash-(assets|pages|copy)-/.test(name) && !keep.includes(name.split("-").at(-1));
      await Promise.all((await caches.keys()).filter(old).map((name) => caches.delete(name)));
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
      if (cacheName !== VM) return cache.put(request, copy);
      // Without enough space for both, the old one goes all the same: then the next visit can save the new one.
      await cache.put(request, copy).catch(() => {});
      await deleteOldSnapshots(cache, request.url);
    })().catch(() => {}),
  );
}

/** All but the present one and the one that the saved copy of the site needs. */
async function deleteOldSnapshots(cache, present) {
  const needed = (await savedCopy())?.vm;
  for (const { url } of await cache.keys()) if (url !== present && new URL(url).pathname !== needed) await cache.delete(url);
}

/** From this version if possible. (The files are the same for everyone, whatever a "Vary" header says.) */
const find = async (request, cacheName) =>
  (await caches.match(request, { cacheName, ignoreVary: true })) ?? caches.match(request, { ignoreVary: true });

/**
 * vm.json says which snapshot to load: one that is saved here, also when a newer one has
 * been announced. First the one that belongs to the pages which are used offline.
 */
async function findVm(key) {
  for (const name of [await offlinePages(), PAGES, ...(await caches.keys())]) {
    const response = await caches.match(key, { cacheName: name, ignoreVary: true });
    if (response && (await caches.match(`/vm/${(await response.clone().json()).state}`, { cacheName: VM, ignoreVary: true }))) return response;
  }
}

/** The pages to use offline: of the version that's here as a whole, if there is one. */
async function offlinePages() {
  const saved = await savedCopy();
  return saved ? `learnbash-copy-${saved.build}` : PAGES;
}

async function fromCache(event, cacheName) {
  const saved = await find(event.request, cacheName);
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
    const saved = await (key.url.endsWith("/vm.json") ? findVm(key) : find(key, await offlinePages()));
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
