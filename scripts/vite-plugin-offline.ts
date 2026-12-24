// Vite plugin: working without a connection.
//   /sw.js          the service worker (scripts/service-worker.js)
//   /offline.json   every page and file, for "Save for offline use" on
//                   /progress/ (src/site/offline.ts)
// Must come last: it lists what the other plugins wrote.
import crypto from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import type { Plugin } from "vite";
import { ROOT } from "./lib/paths.ts";

function filesIn(dir: string): string[] {
  return fs.readdirSync(dir, { recursive: true, withFileTypes: true })
    .filter((e) => e.isFile())
    .map((e) => path.relative(dir, path.join(e.parentPath, e.name)).replaceAll("\\", "/"))
    .sort();
}

export interface OfflineList {
  /** Changes with the assets, whose names change with their contents. */
  build: string;
  /** Changes with the contents of the pages and the machine. Not part of "build": a corrected word must not make the browser load all assets again. */
  texts: string;
  /** Everything together, before compression in transit. */
  bytes: number;
  assets: string[];
  pages: string[];
  vm: string;
}

export function offlinePlugin(): Plugin {
  let outDir = "dist";
  return {
    name: "learnbash-offline",
    configResolved(config) {
      outDir = path.resolve(config.root, config.build.outDir);
    },
    closeBundle() {
      if (!fs.existsSync(path.join(outDir, "vm/vm.json"))) return;
      const files = filesIn(outDir);
      const size = (list: string[]) => list.reduce((sum, f) => sum + fs.statSync(path.join(outDir, f)).size, 0);
      const assets = files.filter((f) => f.startsWith("assets/"));
      const pages = files.filter((f) => f.endsWith("index.html"));
      const { state } = JSON.parse(fs.readFileSync(path.join(outDir, "vm/vm.json"), "utf8")) as { state: string };
      const build = crypto.createHash("sha256").update(assets.join("\n")).digest("hex").slice(0, 12);
      const texts = crypto.createHash("sha256").update(state);
      for (const page of pages) texts.update(page).update(fs.readFileSync(path.join(outDir, page)));
      const list: OfflineList = {
        build,
        texts: texts.digest("hex").slice(0, 12),
        bytes: size([...assets, ...pages, `vm/${state}`]),
        assets: assets.map((f) => `/${f}`),
        pages: pages.map((f) => `/${f.replace(/index\.html$/, "")}`),
        vm: `/vm/${state}`,
      };
      fs.writeFileSync(path.join(outDir, "offline.json"), JSON.stringify(list));
      const worker = fs.readFileSync(path.join(ROOT, "scripts/service-worker.js"), "utf8");
      fs.writeFileSync(path.join(outDir, "sw.js"), worker.replace("__BUILD__", build));
    },
  };
}
