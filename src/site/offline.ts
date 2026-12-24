// Saves the whole site in this browser. The service worker
// (scripts/service-worker.js) then serves it when there's no connection; the
// cache names must be the same as there.
import type { OfflineList } from "../../scripts/vite-plugin-offline.ts";

export const canSaveOffline = () => "serviceWorker" in navigator && "caches" in window;

export async function offlineList(): Promise<OfflineList> {
  const response = await fetch("/offline.json", { cache: "no-cache" });
  if (!response.ok) throw new Error(`offline.json: HTTP ${response.status}`);
  return response.json();
}

/** What was saved here with saveOffline(), if anything. */
export async function savedList(): Promise<OfflineList | undefined> {
  return (await caches.match("/offline.json", { cacheName: "learnbash-saved" }))?.json();
}

export async function saveOffline(list: OfflineList, onProgress: (done: number, total: number) => void): Promise<void> {
  await navigator.storage?.persist?.().catch(() => false);
  const pages = `learnbash-copy-${list.build}`; // see scripts/service-worker.js
  const jobs: Array<[cache: string, url: string]> = [
    ...list.assets.map((url): [string, string] => [`learnbash-assets-${list.build}`, url]),
    ...list.pages.map((url): [string, string] => [pages, url]),
    [pages, "/vm/vm.json"],
    ["learnbash-vm", list.vm],
  ];
  const stop = new AbortController(); // the first failure ends the other downloads too
  const save = async (name: string, url: string) => {
    const cache = await caches.open(name);
    if (name !== pages && (await cache.match(url, { ignoreVary: true }))) return; // never changes
    for (let attempt = 1; ; attempt++) {
      try {
        const response = await fetch(url, { signal: stop.signal });
        if (!response.ok) throw new Error(`${url}: HTTP ${response.status}`);
        return await cache.put(url, response);
      } catch (e) {
        if (stop.signal.aborted || attempt === 3) throw e;
        await new Promise((resolve) => setTimeout(resolve, attempt * 1000));
      }
    }
  };
  const total = jobs.length;
  let done = 0;
  const next = async (): Promise<void> => {
    for (let job = jobs.shift(); job && !stop.signal.aborted; job = jobs.shift()) {
      await save(...job);
      if (!stop.signal.aborted) onProgress(++done, total);
    }
  };
  try {
    await Promise.all(Array.from({ length: 6 }, next));
  } catch (e) {
    stop.abort();
    throw e;
  }
  // Now that all of it is here, the service worker keeps it, and earlier copies can go.
  await (await caches.open("learnbash-saved")).put("/offline.json", new Response(JSON.stringify(list)));
  for (const name of await caches.keys()) if (/^learnbash-(assets|pages|copy)-/.test(name) && !name.endsWith(list.build)) await caches.delete(name);
  const vm = await caches.open("learnbash-vm");
  for (const { url } of await vm.keys()) if (new URL(url).pathname !== list.vm) await vm.delete(url);
}
