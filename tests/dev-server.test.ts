// `npm run dev` must work: start the real Vite dev server and load every page
// and the modules they import. (The browser tests only cover the production
// build, so dev-only breakage would otherwise go unnoticed.)
import { afterAll, beforeAll, expect, test } from "vitest";
import { createServer, type ViteDevServer } from "vite";

let server: ViteDevServer;
let base: string;

beforeAll(async () => {
  server = await createServer({ logLevel: "silent", server: { port: 0, host: "127.0.0.1" } });
  await server.listen();
  base = server.resolvedUrls!.local[0];
});
afterAll(async () => {
  await server?.close();
});

const PAGES: Array<[string, string]> = [
  ["/", "/src/pages/home.ts"],
  ["/challenges/look-around/", "/src/pages/challenge.ts"],
  ["/licenses/", "/src/pages/licenses.ts"],
  ["/practice/", "/src/pages/practice.ts"],
  ["/reference/", "/src/pages/hub.ts"],
  ["/guides/", "/src/pages/hub.ts"],
  ["/howto/", "/src/pages/hub.ts"],
  ["/commands/grep/", "/src/pages/doc.ts"],
  ["/playground/", "/src/pages/playground.ts"],
  ["/explain/", "/src/pages/explain.ts"],
  ["/chmod/", "/src/pages/chmod.ts"],
  ["/cron/", "/src/pages/cron.ts"],
  ["/regex/", "/src/pages/regex.ts"],
  ["/prompt/", "/src/pages/prompt.ts"],
  ["/quiz/", "/src/pages/quiz.ts"],
  ["/start/", "/src/pages/start.ts"],
  ["/progress/", "/src/pages/progress.ts"],
];

for (const [url, entry] of PAGES) {
  test(`dev server serves ${url}`, async () => {
    const html = await fetch(new URL(url, base));
    expect(html.status).toBe(200);
    const text = await html.text();
    expect(text).toContain(entry);
    expect(text).toContain('class="site-header"'); // the shared parts are filled in
    expect(text).not.toMatch(/<!--(header|footer|icons|terminal|list|count|title|body|toc|more|setup|crumbs|lead)/);
  });
}

test("dev server transforms the pages' modules, including the virtual ones", async () => {
  for (const id of [...PAGES.map(([, entry]) => entry), "virtual:exercises", "virtual:exercise/look-around", "virtual:challenge-index", "virtual:practice-index", "virtual:quiz", "virtual:placement", "virtual:command-data", "virtual:search-index", "virtual:licenses"]) {
    const result = await server.transformRequest(id);
    expect(result?.code, id).toBeTruthy();
  }
});
