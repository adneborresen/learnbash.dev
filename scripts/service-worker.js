// The service worker (written to /sw.js by scripts/vite-plugin-offline.ts).
// It keeps what was downloaded in this browser, so Linux doesn't have to be
// downloaded again and pages open without a connection.
//   - Files with a hash in their name never change: taken from the cache.
//   - Pages and vm.json: from the network, the saved copy only when offline.
//     A new version of the site is therefore always seen at once.
//   - /api/ and everything else: not touched.
// A page only works with the files of its own version of the site, so both are
// kept per version ("build"): the present one, and the one that was saved as a
// whole on /progress/ (src/site/offline.ts), until a newer one is there as a whole.
const BUILD = "__BUILD__";
const VM = "learnbash-vm"; // snapshots are large: only the current one, and the one of the saved copy. Each with its vm.json.
const ASSETS = `learnbash-assets-${BUILD}`;
const PAGES = `learnbash-pages-${BUILD}`;
const SAVED = "learnbash-saved";
// The pages of the saved copy are in a cache of their own ("learnbash-copy-…"), which
// this worker only reads: until a new version of the worker takes over, the present
// one gets pages of the new site, and those need files that the copy doesn't have.
const copyOf = (list) => `learnbash-copy-${list.texts}-${list.build}`;

self.addEventListener("install", () => self.skipWaiting());

/** The list of what is in the saved copy (see scripts/vite-plugin-offline.ts); undefined if there is none. */
const savedCopy = async () => (await caches.match("/offline.json", { cacheName: SAVED }))?.json();

self.addEventListener("activate", (event) => {
  event.waitUntil(
    (async () => {
      const saved = await savedCopy();
      const keep = [ASSETS, PAGES, ...(saved ? [`learnbash-assets-${saved.build}`, copyOf(saved)] : [])];
      const old = (name) => /^learnbash-(assets|pages|copy)-/.test(name) && !keep.includes(name);
      await Promise.all((await caches.keys()).filter(old).map((name) => caches.delete(name)));
      await self.clients.claim();
    })(),
  );
});

/** Saves a copy without making the page wait, and without failing it when that doesn't work. */
function save(event, response, how) {
  if (!response.ok || response.type !== "basic" || response.redirected) return;
  event.waitUntil(how(response.clone()).catch(() => {}));
}

const saveIn = (cacheName, request) => async (response) => (await caches.open(cacheName)).put(request, response);

async function saveSnapshot(request, response) {
  const cache = await caches.open(VM);
  try {
    await cache.put(request, response);
  } catch (error) {
    // Without enough space for both, the old one goes all the same: then the next visit can save
    // the new one. But if only the download broke off, the old one is still needed.
    if (error?.name !== "QuotaExceededError") throw error;
  }
  const needed = (await savedCopy())?.vm;
  for (const { url } of await cache.keys()) {
    const { pathname } = new URL(url);
    if (!pathname.startsWith("/vm/state/") || url === request.url || pathname === needed) continue;
    await cache.delete(url);
    await cache.delete(vmJsonOf(pathname.replace("/vm/", "")));
  }
}

/** vm.json names the snapshot. The last one that was announced may never have arrived, so each is kept for itself. */
const vmJsonOf = (state) => `/vm/vm.json?${state}`;
const saveVmJson = async (response) => (await caches.open(VM)).put(vmJsonOf((await response.clone().json()).state), response);

/** From this version if possible. (The files are the same for everyone, whatever a "Vary" header says.) */
const find = async (request, cacheName) =>
  (await caches.match(request, { cacheName, ignoreVary: true })) ?? caches.match(request, { ignoreVary: true });

/** Without a connection: the vm.json of a snapshot that is here. First that of the saved copy, whose pages are used then, or else the latest. */
async function findVm() {
  const cache = await caches.open(VM);
  const saved = await savedCopy();
  const known = [];
  if (saved) known.push(await caches.match("/vm/vm.json", { cacheName: copyOf(saved), ignoreVary: true }));
  for (const { url } of (await cache.keys()).reverse()) if (new URL(url).pathname === "/vm/vm.json") known.push(await cache.match(url, { ignoreVary: true }));
  for (const response of known) if (response && (await cache.match(`/vm/${(await response.clone().json()).state}`, { ignoreVary: true }))) return response;
}

/** The pages to use offline: of the version that's here as a whole, if there is one. */
async function offlinePages() {
  const saved = await savedCopy();
  return saved ? copyOf(saved) : PAGES;
}

async function fromCache(event, cacheName) {
  const { request } = event;
  const saved = await find(request, cacheName);
  if (saved) return saved;
  const response = await fetch(request);
  save(event, response, cacheName === VM ? (copy) => saveSnapshot(request, copy) : saveIn(cacheName, request));
  return response;
}

async function fromNetwork(event) {
  // Without the query and fragment: they don't change the page.
  const key = new Request(new URL(new URL(event.request.url).pathname, self.location.origin));
  const vm = key.url.endsWith("/vm/vm.json");
  try {
    const response = await fetch(event.request);
    save(event, response, vm ? saveVmJson : saveIn(PAGES, key));
    return response;
  } catch (error) {
    const saved = await (vm ? findVm() : find(key, await offlinePages()));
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
