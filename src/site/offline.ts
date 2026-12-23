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

export async function saveOffline(list: OfflineList, onProgress: (done: number, total: number) => void): Promise<void> {
  await navigator.storage?.persist?.().catch(() => false);
  const jobs: Array<[cache: string, url: string]> = [
    ...list.assets.map((url): [string, string] => [`learnbash-assets-${list.build}`, url]),
    ...list.pages.map((url): [string, string] => ["learnbash-pages", url]),
    ["learnbash-pages", "/vm/vm.json"],
    ["learnbash-vm", list.vm],
  ];
  let done = 0;
  const next = async (): Promise<void> => {
    for (let job = jobs.shift(); job; job = jobs.shift()) {
      const [name, url] = job;
      const cache = await caches.open(name);
      const unchanging = name !== "learnbash-pages";
      if (!unchanging || !(await cache.match(url, { ignoreVary: true }))) {
        const response = await fetch(url);
        if (!response.ok) throw new Error(`${url}: HTTP ${response.status}`);
        await cache.put(url, response);
      }
      onProgress(++done, done + jobs.length);
    }
  };
  await Promise.all(Array.from({ length: 6 }, next));
}
