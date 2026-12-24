import { resolve } from "node:path";
import { defineConfig } from "vite";
import { challengesPlugin } from "./scripts/vite-plugin-challenges.ts";
import { docsPlugin } from "./scripts/vite-plugin-docs.ts";
import { headersPlugin } from "./scripts/vite-plugin-headers.ts";
import { layoutPlugin } from "./scripts/vite-plugin-layout.ts";
import { licensesPlugin } from "./scripts/vite-plugin-licenses.ts";
import { offlinePlugin } from "./scripts/vite-plugin-offline.ts";
import { quizPlugin } from "./scripts/vite-plugin-quiz.ts";
import { searchPlugin } from "./scripts/vite-plugin-search.ts";
import { seoPlugin } from "./scripts/vite-plugin-seo.ts";

const page = (file: string) => resolve(import.meta.dirname, file);

export default defineConfig({
  plugins: [
    challengesPlugin(),
    docsPlugin(),
    layoutPlugin(),
    quizPlugin(),
    searchPlugin(),
    licensesPlugin(),
    seoPlugin(),
    headersPlugin(),
    offlinePlugin(),
  ],
  build: {
    rollupOptions: {
      // dev/engine.html (the engine playground) is dev-only and not built.
      input: {
        home: page("index.html"),
        challenge: page("challenge.html"),
        doc: page("doc.html"),
        practice: page("practice/index.html"),
        reference: page("reference/index.html"),
        guides: page("guides/index.html"),
        howto: page("howto/index.html"),
        playground: page("playground/index.html"),
        explain: page("explain/index.html"),
        chmod: page("chmod/index.html"),
        cron: page("cron/index.html"),
        regex: page("regex/index.html"),
        prompt: page("prompt/index.html"),
        quiz: page("quiz/index.html"),
        start: page("start/index.html"),
        progress: page("progress/index.html"),
        licenses: page("licenses/index.html"),
        privacy: page("privacy/index.html"),
        notFound: page("404.html"),
      },
    },
  },
  server: {
    port: 5173,
    host: true,
    allowedHosts: [".trycloudflare.com"],
  },
});
