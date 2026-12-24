// The service worker (scripts/service-worker.js) with a pretend browser around
// it: which files it keeps when new versions of the site come out. In a real
// browser: "offline" in e2e/tools.spec.ts.
import fs from "node:fs";
import { expect, test } from "vitest";

const ORIGIN = "https://learnbash.test";
const absolute = (request: RequestInfo | URL) => new URL(request instanceof Request ? request.url : String(request), ORIGIN).href;

/** The browser's CacheStorage, as far as the worker uses it. `room` is how many Linux snapshots fit in. */
class PretendCaches {
  stores = new Map<string, Map<string, Response>>();
  room = Infinity;

  open = async (name: string) => {
    const store = this.stores.get(name) ?? new Map<string, Response>();
    this.stores.set(name, store);
    return {
      put: async (request: RequestInfo | URL, response: Response) => {
        const url = absolute(request);
        if (url.includes("/vm/state/") && !store.has(url) && store.size >= this.room) throw new DOMException("full", "QuotaExceededError");
        store.set(url, response);
      },
      match: async (request: RequestInfo | URL) => store.get(absolute(request))?.clone(),
      keys: async () => [...store.keys()].map((url) => new Request(url)),
      delete: async (request: RequestInfo | URL) => store.delete(absolute(request)),
    };
  };
  match = async (request: RequestInfo | URL, { cacheName }: { cacheName?: string } = {}) => {
    for (const [name, store] of this.stores) {
      const found = cacheName === undefined || name === cacheName ? store.get(absolute(request)) : undefined;
      if (found) return found.clone();
    }
    return undefined;
  };
  keys = async () => [...this.stores.keys()];
  delete = async (name: string) => this.stores.delete(name);
}

/** One browser in which one version of the site after another is opened. */
class PretendBrowser {
  caches = new PretendCaches();
  online = true;
  private listeners = new Map<string, (event: unknown) => void>();
  private site = { build: "", vm: "" };

  /** Version `build` of the site, with the Linux snapshot `vm`, is on the server, and its worker takes over. */
  async release(build: string, vm: string) {
    this.site = { build, vm };
    this.listeners.clear();
    const self = {
      location: new URL(ORIGIN),
      addEventListener: (type: string, listener: (event: unknown) => void) => this.listeners.set(type, listener),
      skipWaiting: () => undefined,
      clients: { claim: async () => undefined },
    };
    const code = fs.readFileSync(new URL("../scripts/service-worker.js", import.meta.url), "utf8").replace("__BUILD__", build);
    new Function("self", "caches", "fetch", code)(self, this.caches, (request: Request) => this.download(new URL(request.url).pathname));
    await this.send("activate");
  }

  private async download(path: string): Promise<Response> {
    if (!this.online) throw new TypeError("no connection");
    const text = path === "/vm/vm.json" ? JSON.stringify({ state: `state/${this.site.vm}` }) : `${path} of ${this.site.build}`;
    return Object.defineProperty(new Response(text), "type", { value: "basic" });
  }

  private async send(type: string, event: object = {}): Promise<Response | undefined> {
    const waiting: Array<Promise<unknown>> = [];
    let response: Promise<Response> | undefined;
    this.listeners.get(type)!({ ...event, waitUntil: (p: Promise<unknown>) => waiting.push(p), respondWith: (r: Promise<Response>) => (response = r) });
    const result = await response;
    await Promise.all(waiting);
    return result;
  }

  async open(path: string): Promise<string> {
    const request = Object.defineProperty(new Request(ORIGIN + path), "mode", { value: path.endsWith("/") ? "navigate" : "cors" });
    return (await this.send("fetch", { request }))!.text();
  }

  /** What a page with a terminal does: ask which snapshot it is, then load that. Returns its name. */
  async startLinux(): Promise<string> {
    const { state } = JSON.parse(await this.open("/vm/vm.json")) as { state: string };
    await this.open(`/vm/${state}`);
    return state.replace("state/", "");
  }

  /** "Save for offline use" on /progress/ (src/site/offline.ts). */
  async saveCopy() {
    const { build, vm } = this.site;
    for (const [name, path] of [[`learnbash-copy-${build}`, "/"], [`learnbash-copy-${build}`, "/vm/vm.json"], ["learnbash-vm", `/vm/state/${vm}`]])
      await (await this.caches.open(name)).put(path, await this.download(path));
    await (await this.caches.open("learnbash-saved")).put("/offline.json", new Response(JSON.stringify({ build, vm: `/vm/state/${vm}` })));
  }

  snapshots = () => [...(this.caches.stores.get("learnbash-vm")?.keys() ?? [])].map((url) => url.split("/").at(-1));
}

test("without a saved copy, only the latest Linux is kept", async () => {
  const browser = new PretendBrowser();
  for (const n of [1, 2, 3]) {
    await browser.release(`build${n}`, `linux${n}`);
    expect(await browser.startLinux()).toBe(`linux${n}`);
    expect(browser.snapshots()).toEqual([`linux${n}`]);
  }
  browser.online = false;
  expect(await browser.startLinux()).toBe("linux3");
});

test("a copy saved for offline use keeps working after any number of updates", async () => {
  const browser = new PretendBrowser();
  await browser.release("build1", "linux1");
  await browser.startLinux();
  await browser.saveCopy();
  for (const n of [2, 3, 4]) {
    await browser.release(`build${n}`, `linux${n}`);
    // Offline before any page with a terminal was opened in the new version: the worst moment.
    browser.online = false;
    expect(await browser.open("/")).toBe("/ of build1");
    expect(await browser.startLinux(), `after update ${n}`).toBe("linux1");
    browser.online = true;
    expect(await browser.startLinux()).toBe(`linux${n}`);
    expect(browser.snapshots()).toEqual(["linux1", `linux${n}`]);
    // The pages of the copy get the Linux that was saved with them, not a newer one.
    browser.online = false;
    expect(await browser.startLinux()).toBe("linux1");
    browser.online = true;
  }
});

test("when storage is full, the saved copy stays and the rest makes room", async () => {
  const browser = new PretendBrowser();
  browser.caches.room = 2;
  await browser.release("build1", "linux1");
  await browser.startLinux();
  await browser.saveCopy();
  await browser.release("build2", "linux2");
  await browser.startLinux();
  await browser.release("build3", "linux3");
  await browser.startLinux(); // doesn't fit
  expect(browser.snapshots()).toEqual(["linux1"]);
  await browser.startLinux(); // now it does
  expect(browser.snapshots()).toEqual(["linux1", "linux3"]);
});
