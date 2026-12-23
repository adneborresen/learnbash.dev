// The header and footer every page shares. Pages contain the placeholders
// <!--icons-->, <!--header-->, <!--terminal-->, <!--drawer--> and <!--footer-->;
// scripts/vite-plugin-layout.ts fills them in.
import {
  EXPLAIN_URL,
  GUIDES_URL,
  HOME_URL,
  HOWTO_URL,
  LICENSES_URL,
  PLAYGROUND_URL,
  PRACTICE_URL,
  PRIVACY_URL,
  PROGRESS_URL,
  QUIZ_URL,
  REFERENCE_URL,
} from "../../src/site/routes.ts";

const NAV: Array<[url: string, label: string]> = [
  ["/#challenges", "Course"],
  [PRACTICE_URL, "Practice"],
  [REFERENCE_URL, "Reference"],
  [GUIDES_URL, "Guides"],
  [PLAYGROUND_URL, "Playground"],
];

/** Which menu entry a page belongs to. */
function activeEntry(url: string): string | undefined {
  if (url === HOME_URL || url.startsWith("/challenges/")) return "/#challenges";
  if (/^\/(commands|syntax|errors)\//.test(url)) return REFERENCE_URL;
  if (url.startsWith(HOWTO_URL)) return GUIDES_URL;
  return NAV.map(([entry]) => entry).find((entry) => url.startsWith(entry));
}

export function headerHtml(url: string): string {
  const active = activeEntry(url);
  const links = NAV.map(
    ([href, label]) => `<a href="${href}"${href === active ? ` aria-current="${url === href ? "page" : "true"}"` : ""}>${label}</a>`,
  ).join("\n    ");
  return `<a class="skip-link" href="#main">Skip to content</a>
<header class="site-header">
  <a class="brand" href="/">learnbash<span>.dev</span></a>
  <nav class="site-nav" aria-label="Main">
    ${links}
  </nav>
  <button type="button" class="search-button" data-search aria-label="Search" aria-keyshortcuts="/">
    <svg viewBox="0 0 24 24" width="18" height="18" aria-hidden="true"><path fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" d="M20 20l-4.5-4.5M17 10.5a6.5 6.5 0 1 1-13 0 6.5 6.5 0 0 1 13 0z"/></svg>
    <span>Search</span> <kbd aria-hidden="true">/</kbd>
  </button>
</header>`;
}

export function footerHtml(): string {
  const links: Array<[string, string]> = [
    ["/#challenges", "Course"],
    [PRACTICE_URL, "Practice"],
    [QUIZ_URL, "Quiz"],
    [REFERENCE_URL, "Reference"],
    [GUIDES_URL, "Guides"],
    [HOWTO_URL, "How do I …?"],
    [EXPLAIN_URL, "Explain a command"],
    [PLAYGROUND_URL, "Playground"],
    [PROGRESS_URL, "Your progress"],
    [LICENSES_URL, "Licenses &amp; source code"],
    [PRIVACY_URL, "Privacy"],
  ];
  return `<footer class="site-footer">
  <nav aria-label="All pages">
    ${links.map(([href, label]) => `<a href="${href}">${label}</a>`).join("\n    ")}
  </nav>
  <span>© 2026 learnbash.dev · Free, no sign-up, no ads</span>
</footer>`;
}

/** The Linux terminal with its loading screen and extra keys; see src/site/machine.ts. */
const TERMINAL = `<div class="term-frame">
      <p class="term-access"><a href="#after-term">Skip the terminal</a>
        <button type="button" id="screen-reader" aria-pressed="false">Read the terminal's output aloud (screen reader)</button>
        <span id="term-help">Shift+Tab leaves the terminal.</span></p>
      <div id="term"></div>
      <div class="loading" id="loading" role="status">
        <p id="loading-text">Starting Linux…</p>
        <progress id="loading-progress" max="1" aria-label="Download"></progress>
        <button type="button" id="retry" hidden>Try again</button>
      </div>
    </div>
    <div class="keys" id="keys"></div>
    <span id="after-term" tabindex="-1"></span>`;

/** The terminal at the bottom of the window; see src/site/drawer.ts. */
const DRAWER = `<aside class="drawer" id="drawer" aria-label="Linux terminal" hidden>
  <div class="drawer-bar">
    <strong>Terminal</strong>
    <span id="drawer-note" role="status"></span>
    <button type="button" id="drawer-reset" disabled>Start over</button>
    <button type="button" id="drawer-close">Close</button>
  </div>
  ${TERMINAL}
</aside>`;

const ICONS = `<link rel="icon" href="/favicon.svg" type="image/svg+xml">
  <link rel="icon" href="/favicon.ico" sizes="32x32">
  <link rel="icon" href="/icon-192.png" type="image/png" sizes="192x192">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png">
  <link rel="manifest" href="/site.webmanifest">
  <meta name="theme-color" media="(prefers-color-scheme: light)" content="#ffffff">
  <meta name="theme-color" media="(prefers-color-scheme: dark)" content="#1a1d22">`;

/** Fills in the shared parts of a page. */
export function withLayout(html: string, url: string): string {
  return html
    .replace("<!--icons-->", () => ICONS)
    .replace("<!--header-->", () => headerHtml(url))
    .replace("<!--terminal-->", () => TERMINAL)
    .replace("<!--drawer-->", () => DRAWER)
    .replace("<!--footer-->", () => footerHtml());
}
