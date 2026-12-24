// The service worker (scripts/service-worker.js) and "Save for offline use"
// (src/site/offline.ts) with a pretend browser around them: what is kept when
// new versions of the site come out, and when a download breaks off. In a real
// browser: "offline" in e2e/tools.spec.ts.
import fs from "node:fs";
import { afterEach, expect, test, vi } from "vitest";
import { saveOffline } from "../src/site/offline.ts";

const ORIGIN = "https://learnbash.test";
const absolute = (request: RequestInfo | URL) => new URL(request instanceof Request ? request.url : String(request), ORIGIN).href;

/** The browser's CacheStorage, as far as it's used here. `room` is how many Linux snapshots fit in. */
class PretendCaches {
  stores = new Map<string, Map<string, Response>>();
  room = Infinity;

  open = async (name: string) => {
    const store = this.stores.get(name) ?? new Map<string, Response>();
    this.stores.set(name, store);
    return {
      put: async (request: RequestInfo | URL, response: Response) => {
        const url = absolute(request);
        if (url.includes("/vm/state/") && !store.has(url) && [...store.keys()].filter((u) => u.includes("/vm/state/")).length >= this.room) throw new DOMException("full", "QuotaExceededError");
        const body = await response.arrayBuffer(); // fails when the download breaks off
        store.delete(url); // what was put there last is the last of the keys
        store.set(url, new Response(body));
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
  /** Downloads whose path begins like this break off in the middle. */
  breaksOff?: string;
  /** Called when a path is asked for, before it's answered. */
  onDownload?: (path: string) => Promise<void> | void;
  private listeners = new Map<string, (event: unknown) => void>();
  private site = { build: "", vm: "" };

  constructor() {
    vi.stubGlobal("caches", this.caches);
    vi.stubGlobal("navigator", {});
    // A page's requests go through the worker, but the worker leaves these alone if they aren't opened as a page.
    vi.stubGlobal("fetch", (path: string) => (/^\/(assets|vm)\//.test(path) ? this.request(path) : this.download(path)));
    vi.stubGlobal("setTimeout", (next: () => void) => void setImmediate(next)); // no pause before it tries again
  }

  /** Version `build` of the site, with the Linux snapshot `vm`, is on the server. */
  publish(build: string, vm: string) {
    this.site = { build, vm };
  }

  /** It's on the server, and its worker takes over. */
  async release(build: string, vm: string) {
    this.publish(build, vm);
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
    await this.onDownload?.(path);
    if (!this.online) throw new TypeError("no connection");
    const { build, vm } = this.site;
    const list = { build, texts: `texts-of-${vm}`, bytes: 1, assets: ["/assets/a.js", "/assets/b.js"].map((f) => f.replace(".", `-${build}.`)), pages: ["/", "/playground/"], vm: `/vm/state/${vm}` };
    if (/^\/(assets|vm\/state)\//.test(path) && ![...list.assets, list.vm].includes(path)) return new Response("", { status: 404 }); // of an earlier version
    const text = path === "/vm/vm.json" ? JSON.stringify({ state: `state/${vm}` }) : path === "/offline.json" ? JSON.stringify(list) : `${path} of ${build} with ${vm}`;
    const broken = () => new ReadableStream({ start: (c) => (c.enqueue(new TextEncoder().encode("half")), c.error(new TypeError("network error"))) });
    const response = new Response(this.breaksOff && path.startsWith(this.breaksOff) ? broken() : text);
    return Object.defineProperty(response, "type", { value: "basic" });
  }

  private async send(type: string, event: object = {}): Promise<Response | undefined> {
    const waiting: Array<Promise<unknown>> = [];
    let response: Promise<Response> | undefined;
    this.listeners.get(type)!({ ...event, waitUntil: (p: Promise<unknown>) => waiting.push(p), respondWith: (r: Promise<Response>) => (response = r) });
    const result = await response;
    await Promise.all(waiting);
    return result;
  }

  private async request(path: string): Promise<Response> {
    const request = Object.defineProperty(new Request(ORIGIN + path), "mode", { value: path.endsWith("/") ? "navigate" : "cors" });
    return (await this.send("fetch", { request }))!;
  }

  open = async (path: string): Promise<string> => (await this.request(path)).text();

  /** What a page with a terminal does: ask which snapshot it is, then load that. Returns its name. */
  async startLinux(): Promise<string> {
    const { state } = JSON.parse(await this.open("/vm/vm.json")) as { state: string };
    const contents = await this.open(`/vm/${state}`);
    expect(contents).toContain(`/vm/${state} of `);
    return state.replace("state/", "");
  }

  /** The page and the Linux that are there without a connection. */
  async offline(): Promise<string> {
    this.online = false;
    try {
      const pages = [await this.open("/"), await this.open("/playground/")].map((text) => / of (.*)/.exec(text)?.[1]);
      expect(pages[1]).toBe(pages[0]);
      const build = /^\S+/.exec(pages[0] ?? "none")![0];
      if (pages[0]) expect(await this.open(`/assets/a-${build}.js`)).toContain(build);
      return `${pages[0]}, starts ${await this.startLinux()}`;
    } finally {
      this.online = true;
    }
  }

  snapshots = () => [...(this.caches.stores.get("learnbash-vm")?.keys() ?? [])].filter((url) => url.includes("/state/")).map((url) => url.split("/").at(-1));
}

const save = () => saveOffline(() => undefined);
afterEach(() => void vi.unstubAllGlobals());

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
  await save();
  for (const n of [2, 3, 4]) {
    await browser.release(`build${n}`, `linux${n}`);
    // Offline before any page with a terminal was opened in the new version: the worst moment.
    expect(await browser.offline(), `after update ${n}`).toBe("build1 with linux1, starts linux1");
    expect(await browser.startLinux()).toBe(`linux${n}`);
    expect(browser.snapshots()).toEqual(["linux1", `linux${n}`]);
    // The pages of the copy get the Linux that was saved with them, not a newer one.
    expect(await browser.offline()).toBe("build1 with linux1, starts linux1");
  }
  await save();
  expect(browser.snapshots()).toEqual(["linux4"]);
  expect(await browser.offline()).toBe("build4 with linux4, starts linux4");
  expect((await browser.caches.keys()).filter((name) => /build[123]/.test(name))).toEqual([]);
});

// The names of the scripts and styles, and with them "build", stay the same when only a text or Linux changes.
test.each(["build1", "build2"])("an update of the copy that breaks off leaves the old copy as it was (%s)", async (build) => {
  for (const part of ["/vm/state/", "/vm/vm.json", "/playground/", "/assets/"]) {
    const browser = new PretendBrowser();
    await browser.release("build1", "linux1");
    await save();
    await browser.release(build, "linux2");
    browser.breaksOff = part;
    if (part === "/assets/" && build === "build1") continue; // they are here already
    await expect(save(), part).rejects.toThrow();
    expect((await browser.caches.keys()).filter((name) => name.includes("-copy-"))).toEqual(["learnbash-copy-texts-of-linux1-build1"]);
    expect(await browser.offline(), part).toBe("build1 with linux1, starts linux1");
    browser.breaksOff = undefined;
    await save();
    expect(await browser.offline(), part).toBe(`${build} with linux2, starts linux2`);
    expect(browser.snapshots()).toEqual(["linux2"]);
  }
});

test.each(["build1", "build2"])("a new version that comes out while a copy is saved: the copy is of one version (%s)", async (build) => {
  for (const moment of ["/offline.json", "/assets/a-build1.js", "/", "/vm/vm.json", "/vm/state/linux1"])
    for (const takesOver of [false, true]) {
      const browser = new PretendBrowser();
      await browser.release("build1", "linux1");
      browser.onDownload = async (path) => {
        if (path !== moment) return;
        browser.onDownload = undefined;
        // Its worker too, when another tab opens a page of it.
        if (takesOver) await browser.release(build, "linux2");
        else browser.publish(build, "linux2");
      };
      await save();
      expect(await browser.offline(), `${moment} ${takesOver}`).toBe(`${build} with linux2, starts linux2`);
    }
});

test("saving it again while a new version comes out doesn't touch the copy that's there", async () => {
  const browser = new PretendBrowser();
  await browser.release("build1", "linux1");
  await save();
  const asked: string[] = [];
  browser.onDownload = (path) => void asked.push(path);
  await save();
  expect(asked).toEqual(["/offline.json"]);
});

test("when everything is deleted while a copy is saved, it doesn't count as saved", async () => {
  const browser = new PretendBrowser();
  await browser.release("build1", "linux1");
  browser.onDownload = (path) => {
    if (path === "/vm/state/linux1") browser.caches.stores.clear();
  };
  await expect(save()).rejects.toThrow("not everything");
});

test("without a saved copy, the last Linux stays until the new one has arrived", async () => {
  for (const build of ["build1", "build2"]) {
    const browser = new PretendBrowser();
    await browser.release("build1", "linux1");
    await browser.startLinux();
    await browser.release(build, "linux2");
    browser.breaksOff = "/vm/state/";
    await expect(browser.startLinux()).rejects.toThrow("network error");
    expect(browser.snapshots()).toEqual(["linux1"]);
    browser.breaksOff = undefined;
    browser.online = false;
    expect(await browser.startLinux()).toBe("linux1");
    browser.online = true;
    expect(await browser.startLinux()).toBe("linux2");
    expect(browser.snapshots()).toEqual(["linux2"]);
  }
});

test("when storage is full, the saved copy stays and the rest makes room", async () => {
  const browser = new PretendBrowser();
  browser.caches.room = 2;
  await browser.release("build1", "linux1");
  await browser.startLinux();
  await save();
  await browser.release("build2", "linux2");
  await browser.startLinux();
  await browser.release("build3", "linux3");
  await browser.startLinux(); // doesn't fit
  expect(browser.snapshots()).toEqual(["linux1"]);
  await browser.startLinux(); // now it does
  expect(browser.snapshots()).toEqual(["linux1", "linux3"]);
});
