// Vite plugin: what search engines and link previews see.
// - Every public page gets a canonical URL (the site is also reachable at
//   learnbash.pages.dev) and Open Graph tags, so a shared link shows a title,
//   a summary and a picture. Challenge pages get theirs from the challenges
//   plugin, which writes them after the build (withHeadTags below).
// - The home page names the site for search engines (schema.org WebSite), so
//   results can show "learnbash.dev" as the site name.
// - The build writes sitemap.xml with every page and robots.txt pointing to it.
import type { Plugin } from "vite";
import {
  challengeUrl,
  CHMOD_URL,
  CRON_URL,
  EXPLAIN_URL,
  GUIDES_URL,
  HOWTO_URL,
  HOME_URL,
  LICENSES_URL,
  PLAYGROUND_URL,
  PRACTICE_URL,
  practiceUrl,
  PRIVACY_URL,
  PROMPT_URL,
  QUIZ_URL,
  REFERENCE_URL,
  REGEX_URL,
  SITE_ORIGIN,
  START_URL,
} from "../src/site/routes.ts";
import { loadAllExercises } from "./lib/challenges.ts";
import { loadDocs } from "./lib/docs.ts";

export const SITE_NAME = "learnbash.dev";

/** Made by scripts/make-icons.ts. */
export const OG_IMAGE = { path: "/og-image.png", width: 1200, height: 630 };

/** Public pages with their own HTML file. Not listed: the templates, 404.html and /progress/ (personal). */
export const PAGE_URLS = [
  HOME_URL,
  PRACTICE_URL,
  REFERENCE_URL,
  GUIDES_URL,
  HOWTO_URL,
  QUIZ_URL,
  START_URL,
  EXPLAIN_URL,
  CHMOD_URL,
  CRON_URL,
  REGEX_URL,
  PROMPT_URL,
  PLAYGROUND_URL,
  LICENSES_URL,
  PRIVACY_URL,
];

/** A page above another one, for the path search results show. */
export interface Crumb {
  name: string;
  url: string;
}

/** `<` is escaped so no text can end the script early. */
const jsonLd = (data: Record<string, unknown>): string =>
  `<script type="application/ld+json">${JSON.stringify({ "@context": "https://schema.org", ...data }).replace(/</g, "\\u003c")}</script>`;

/**
 * Adds the canonical link and preview tags to a page, using its own <title>
 * and meta description (already HTML-escaped, so they are reused as they are).
 */
export function withHeadTags(html: string, url: string, crumbs: Crumb[] = []): string {
  const title = /<title>([^<]*)<\/title>/.exec(html)?.[1];
  const description = /<meta name="description" content="([^"]*)">/.exec(html)?.[1];
  if (!title || !description) throw new Error(`${url}: a page needs a <title> and a meta description`);
  const tags = [
    `<link rel="canonical" href="${SITE_ORIGIN}${url}">`,
    `<meta property="og:type" content="website">`,
    `<meta property="og:site_name" content="${SITE_NAME}">`,
    `<meta property="og:title" content="${title}">`,
    `<meta property="og:description" content="${description}">`,
    `<meta property="og:url" content="${SITE_ORIGIN}${url}">`,
    `<meta property="og:image" content="${SITE_ORIGIN}${OG_IMAGE.path}">`,
    `<meta property="og:image:width" content="${OG_IMAGE.width}">`,
    `<meta property="og:image:height" content="${OG_IMAGE.height}">`,
    `<meta property="og:image:alt" content="A terminal running grep: learn Bash in a real Linux terminal, in your browser.">`,
    `<meta name="twitter:card" content="summary_large_image">`,
  ];
  if (url === HOME_URL) {
    tags.push(jsonLd({ "@type": "WebSite", name: SITE_NAME, url: `${SITE_ORIGIN}${HOME_URL}` }));
    tags.push(
      jsonLd({
        "@type": "Course",
        name: "Learn Bash and Linux",
        description,
        provider: { "@type": "Organization", name: SITE_NAME, sameAs: `${SITE_ORIGIN}${HOME_URL}` },
        isAccessibleForFree: true,
        inLanguage: "en",
      }),
    );
  }
  if (crumbs.length > 0) {
    const itemListElement = crumbs.map((c, i) => ({ "@type": "ListItem", position: i + 1, name: c.name, item: `${SITE_ORIGIN}${c.url}` }));
    tags.push(jsonLd({ "@type": "BreadcrumbList", itemListElement }));
  }
  return html.replace("</head>", () => tags.map((t) => `  ${t}\n`).join("") + "</head>");
}

export function sitemap(urls: string[]): string {
  const entries = urls.map((u) => `  <url><loc>${SITE_ORIGIN}${u}</loc></url>\n`).join("");
  return `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${entries}</urlset>\n`;
}

export function seoPlugin(): Plugin {
  return {
    name: "learnbash-seo",
    transformIndexHtml(html, ctx) {
      const url = ctx.path.replace(/index\.html$/, "");
      return PAGE_URLS.includes(url) ? withHeadTags(html, url) : html;
    },
    generateBundle() {
      const { challenges, practice } = loadAllExercises();
      const urls = [
        ...PAGE_URLS,
        ...challenges.map((c) => challengeUrl(c.meta.id)),
        ...practice.map((p) => practiceUrl(p.meta.id)),
        ...loadDocs().docs.map((d) => d.url),
      ];
      this.emitFile({ type: "asset", fileName: "sitemap.xml", source: sitemap(urls) });
      this.emitFile({
        type: "asset",
        fileName: "robots.txt",
        source: `User-agent: *\nAllow: /\n\nSitemap: ${SITE_ORIGIN}/sitemap.xml\n`,
      });
    },
  };
}
