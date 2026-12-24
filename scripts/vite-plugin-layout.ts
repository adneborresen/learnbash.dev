// Vite plugin: puts the shared header and footer into every page. The
// templates for exercises and documents are filled in per page instead, by
// their own plugins, because the active menu entry differs.
import type { Plugin } from "vite";
import { withLayout } from "./lib/layout.ts";

const TEMPLATES = ["/challenge.html", "/doc.html"];

export function layoutPlugin(): Plugin {
  return {
    name: "learnbash-layout",
    transformIndexHtml: {
      order: "pre",
      handler(html, ctx) {
        if (TEMPLATES.includes(ctx.path)) return ctx.originalUrl ? withLayout(html, ctx.originalUrl.split("?")[0]) : html;
        return withLayout(html, ctx.path.replace(/index\.html$/, ""));
      },
    },
  };
}
