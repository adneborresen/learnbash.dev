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

const same = (a: OfflineList | undefined, b: OfflineList) => a?.build === b.build && a.texts === b.texts;

/** Whether the copy that is saved here is the present version of the site. */
export const upToDate = (saved: OfflineList | undefined, now: OfflineList) => same(saved, now);

const assetsOf = (list: OfflineList) => `learnbash-assets-${list.build}`;
/** Every copy has its own: until it's complete, the one from before stays as it is. */
const pagesOf = (list: OfflineList) => `learnbash-copy-${list.texts}-${list.build}`;
const VM = "learnbash-vm";

/** Saves the present version of the site. Until all of it is here, an earlier copy stays and works. */
export async function saveOffline(onProgress: (done: number, total: number) => void): Promise<void> {
  await navigator.storage?.persist?.().catch(() => false);
  try {
    await savePresent(onProgress);
  } finally {
    // What is there of a copy that didn't become complete, now or in a tab that was closed.
    const saved = await savedList();
    for (const name of await caches.keys()) if (name.startsWith("learnbash-copy-") && !(saved && name === pagesOf(saved))) await caches.delete(name);
  }
}

async function savePresent(onProgress: (done: number, total: number) => void): Promise<void> {
  for (let attempt = 1; ; attempt++) {
    const list = await offlineList();
    if (same(await savedList(), list) && (await missing(list)).length === 0) return;
    let problem: unknown;
    try {
      await download(list, onProgress);
      if ((await missing(list)).length > 0) problem = new Error("not everything is there: was it deleted in the meantime?");
    } catch (e) {
      problem = e;
    }
    // Pages have the same address in every version. If a new one has come out since, some may be
    // of that one, and its service worker has deleted what was here of this one.
    if (same(await offlineList(), list)) {
      if (problem !== undefined) throw problem;
      return use(list);
    }
    if (attempt === 3) throw new Error("the site changed again and again while it was saved");
  }
}

/** What isn't here of a copy. */
async function missing(list: OfflineList): Promise<string[]> {
  const parts: Array<[cache: string, paths: string[]]> = [[assetsOf(list), list.assets], [pagesOf(list), [...list.pages, "/vm/vm.json"]], [VM, [list.vm]]];
  const lacks = async ([name, paths]: [string, string[]]) => {
    const here = new Set((await (await caches.open(name)).keys()).map(({ url }) => new URL(url).pathname));
    return paths.filter((path) => !here.has(path));
  };
  return (await Promise.all(parts.map(lacks))).flat();
}

async function download(list: OfflineList, onProgress: (done: number, total: number) => void): Promise<void> {
  const pages = pagesOf(list);
  const jobs: Array<[cache: string, url: string]> = [
    ...list.assets.map((url): [string, string] => [assetsOf(list), url]),
    ...list.pages.map((url): [string, string] => [pages, url]),
    [pages, "/vm/vm.json"],
    [VM, list.vm],
  ];
  const stop = new AbortController(); // the first failure ends the other downloads too
  const save = async (name: string, url: string) => {
    const cache = await caches.open(name);
    if (name !== pages && (await cache.match(url, { ignoreVary: true }))) return; // never changes
    for (let attempt = 1; ; attempt++) {
      try {
        const response = await fetch(url, { signal: stop.signal, cache: name === pages ? "no-cache" : "default" });
        if (!response.ok) throw new Error(`${url}: HTTP ${response.status}`);
        // Without a connection, the service worker answers with the one of an earlier version.
        if (url === "/vm/vm.json" && `/vm/${((await response.clone().json()) as { state: string }).state}` !== list.vm) throw new Error("vm.json is of another version");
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
}

/** All of it is here: from now on it's what the service worker uses offline, and what belongs to earlier versions can go. */
async function use(list: OfflineList): Promise<void> {
  await (await caches.open("learnbash-saved")).put("/offline.json", new Response(JSON.stringify(list)));
  const keep = [assetsOf(list), `learnbash-pages-${list.build}`];
  for (const name of await caches.keys()) if (/^learnbash-(assets|pages)-/.test(name) && !keep.includes(name)) await caches.delete(name);
  const vm = await caches.open(VM);
  for (const { url } of await vm.keys()) if (new URL(url).pathname !== list.vm) await vm.delete(url);
}
