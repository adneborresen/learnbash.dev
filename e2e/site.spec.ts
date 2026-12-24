// The other pages and the HTTP headers they are served with.
import { expect, test } from "@playwright/test";
import { loadAllExercises } from "../scripts/lib/challenges.ts";
import { loadDocs } from "../scripts/lib/docs.ts";
import { PAGE_URLS } from "../scripts/vite-plugin-seo.ts";

const { challenges, practice } = loadAllExercises();
const { docs } = loadDocs();
const inFirstPart = challenges.filter((c) => c.meta.module === challenges[0].meta.module).length;

test("landing page lists the course and continues where you left off", async ({ page }) => {
  await page.goto("/");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Learn Bash in a real Linux terminal");
  const parts = page.locator("#parts .part");
  await expect(parts).toHaveCount(new Set(challenges.map((c) => c.meta.module)).size);
  await expect(parts.first().locator("h4")).toHaveText("Part 1: Find your way and work with files");
  const items = page.locator("#parts li");
  await expect(items).toHaveCount(challenges.length);
  await expect(items.first()).toBeVisible(); // the first part is open, the others aren't
  await expect(parts.nth(1).locator("li").first()).toBeHidden();
  await expect(page.getByRole("link", { name: "Start the first challenge →" })).toHaveAttribute("href", "/challenges/look-around/");

  await page.evaluate(() =>
    localStorage.setItem("learnbash:progress:v1", JSON.stringify({ solved: { "look-around": "2026-01-01T00:00:00Z" }, hints: {} })),
  );
  await page.reload();
  await expect(page.getByText(`You've solved 1 of ${challenges.length}.`)).toBeVisible();
  await expect(parts.first()).toContainText(`1 of ${inFirstPart} solved`);
  await expect(page.locator("#start")).toHaveText("Continue: Find your desk →");
  await expect(items.first()).toHaveClass(/solved/);

  // A link to a part opens it.
  await page.goto("/#part-2");
  await expect(parts.nth(1).locator("li").first()).toBeVisible();
});

test("completions from when the course was smaller still count", async ({ page }) => {
  const existing = ["look-around", "find-your-desk", "back-on-track", "read-the-welcome-note", "read-the-memo", "make-room", "make-a-backup", "remove-the-junk", "rename-and-clean", "the-interns-logs", "lost-spreadsheet", "which-log-broke", "how-many-errors", "write-the-report", "top-visitor", "permission-denied"];
  await page.addInitScript((ids) => localStorage.setItem("learnbash:progress:v1", JSON.stringify({ solved: Object.fromEntries(ids.map((id) => [id, "2026-01-01T00:00:00Z"])), hints: {} })), existing);
  await page.goto("/");
  await expect(page.getByText(`You've solved 16 of ${challenges.length}.`)).toBeVisible();
  await expect(page.locator("#start")).toHaveAttribute("href", "/challenges/get-your-prompt-back/");
  await page.goto("/challenges/desk-ready/");
  await expect(page.locator("#solved-next")).toHaveAttribute("href", "/challenges/lost-spreadsheet/");
});

test("practice: filters, and a link to every exercise", async ({ page }) => {
  await page.goto("/practice/");
  const items = page.locator("section.kind li[data-id]");
  await expect(items).toHaveCount(practice.length);
  await page.getByLabel("Level").selectOption("Easy");
  const easy = practice.filter((p) => p.meta.level === "Easy").length;
  await expect(items.filter({ visible: true })).toHaveCount(easy);
  await expect(page.locator("#practice-summary")).toContainText(`${easy} of ${practice.length} exercises`);
});

test("every page links icons that exist", async ({ page, request }) => {
  for (const url of ["/", "/challenges/look-around/", "/commands/grep/", "/playground/", "/licenses/", "/privacy/"]) {
    await page.goto(url);
    const hrefs = await page.locator('link[rel="icon"], link[rel="apple-touch-icon"]').evaluateAll((links) =>
      links.map((l) => l.getAttribute("href")!),
    );
    expect(hrefs).toEqual(["/favicon.svg", "/favicon.ico", "/icon-192.png", "/apple-touch-icon.png"]);
    for (const href of hrefs) expect((await request.get(href)).ok(), href).toBe(true);
  }
});

test("the home page names the site for search engines", async ({ page }) => {
  await page.goto("/");
  const data = (await page.locator('script[type="application/ld+json"]').allTextContents()).map((t) => JSON.parse(t));
  expect(data[0]).toEqual({ "@context": "https://schema.org", "@type": "WebSite", name: "learnbash.dev", url: "https://learnbash.dev/" });
  expect(data[1]).toMatchObject({ "@type": "Course", isAccessibleForFree: true });
});

test("licenses page lists the Linux packages and links to their source code", async ({ page }) => {
  await page.goto("/licenses/");
  await expect(page.locator("#alpine-version")).toHaveText(/^3\.\d+\.\d+$/);
  for (const pkg of ["bash", "coreutils", "linux-lts", "busybox"]) {
    await expect(page.locator("#linux-packages tr", { hasText: pkg }).first()).toBeVisible();
  }
  await expect(page.locator("#linux-packages")).toContainText("GPL-3.0-or-later");
  await expect(page.locator("#sources-link")).toHaveAttribute(
    "href",
    /^https:\/\/github\.com\/adneborresen\/learnbash\.dev\/releases\/tag\/image-sources-[0-9a-f]{12}$/,
  );
  for (const name of ["v86", "@xterm/xterm", "SeaBIOS and SeaVGABIOS"]) {
    await expect(page.locator("#web-components summary", { hasText: name })).toBeVisible();
  }
});

test("challenge pages show their story without JavaScript (what search engines see)", async ({ browser }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  await page.goto("/challenges/top-visitor/");
  await expect(page.getByRole("heading", { level: 1 })).toHaveText("Top visitor");
  await expect(page.locator("#story")).not.toBeEmpty();
  await expect(page.locator("#goal")).not.toBeEmpty();
  await expect(page.locator("#explanation")).toBeEmpty(); // spoiler: only shown once solved
  await context.close();
});

test("link previews, canonical URLs and the sitemap", async ({ page, request }) => {
  const pages = { "/": "learnbash.dev: learn Bash", "/challenges/look-around/": "Look around", "/licenses/": "Licenses", "/privacy/": "Privacy", "/commands/grep/": "grep command", "/quiz/": "Bash quiz" };
  for (const [url, title] of Object.entries(pages)) {
    await page.goto(url);
    const head = page.locator("head");
    await expect(head.locator('link[rel="canonical"]')).toHaveAttribute("href", `https://learnbash.dev${url}`);
    await expect(head.locator('meta[property="og:url"]')).toHaveAttribute("content", `https://learnbash.dev${url}`);
    await expect(head.locator('meta[property="og:title"]')).toHaveAttribute("content", new RegExp(`^${title}`));
    await expect(head.locator('meta[property="og:description"]')).toHaveAttribute("content", /\w/);
    await expect(head.locator('meta[property="og:image"]')).toHaveAttribute("content", "https://learnbash.dev/og-image.png");
  }
  const image = await request.get("/og-image.png");
  expect(image.headers()["content-type"]).toBe("image/png");

  const sitemap = await (await request.get("/sitemap.xml")).text();
  const locs = [...sitemap.matchAll(/<loc>([^<]+)<\/loc>/g)].map((m) => m[1]);
  expect(locs).toHaveLength(PAGE_URLS.length + challenges.length + practice.length + docs.length);
  expect(locs).toContain("https://learnbash.dev/challenges/permission-denied/");
  for (const loc of locs) expect((await request.get(new URL(loc).pathname)).ok(), loc).toBe(true);
  expect(sitemap).not.toContain("/progress/"); // personal
  expect(await (await request.get("/robots.txt")).text()).toContain("Sitemap: https://learnbash.dev/sitemap.xml");
});

test("headers: security policy everywhere, long caching only for hashed files", async ({ page, request }) => {
  const res = (await page.goto("/challenges/look-around/"))!;
  expect(res.headers()["content-security-policy"]).toContain("script-src 'self' 'wasm-unsafe-eval'");
  expect(res.headers()["x-frame-options"]).toBe("DENY");

  const vm = await request.get("/vm/vm.json");
  expect(vm.headers()["cache-control"]).toBe("no-cache");
  const { state } = await vm.json();
  const snapshot = await request.head(`/vm/${state}`);
  expect(snapshot.ok()).toBe(true);
  expect(snapshot.headers()["cache-control"]).toBe("public, max-age=31536000, immutable");
});
