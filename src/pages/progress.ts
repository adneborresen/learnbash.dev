// The learner's own page: what's solved, moving it to another browser,
// certificates, and deleting everything this site keeps.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import challenges from "virtual:challenge-index";
import practice from "virtual:practice-index";
import { PARTS } from "../content/parts.ts";
import { keepShowing } from "../site/exercise-list.ts";
import { ProgressStore } from "../site/progress.ts";
import { readExport, writeExport } from "../site/progress-file.ts";
import { canSaveOffline, offlineList, savedList, saveOffline, upToDate } from "../site/offline.ts";
import { printCertificate } from "../site/certificate.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const progress = new ProgressStore();

function stat(name: string, solved: number, total: number): HTMLElement {
  const div = document.createElement("div");
  div.className = "stat";
  const dt = document.createElement("dt");
  dt.textContent = name;
  const dd = document.createElement("dd");
  dd.textContent = `${solved} of ${total}`;
  const bar = document.createElement("progress");
  bar.max = Math.max(1, total);
  bar.value = solved;
  bar.setAttribute("aria-label", `${name}: ${solved} of ${total}`);
  dd.append(bar);
  div.append(dt, dd);
  return div;
}

const levels = [...new Set(PARTS.map((p) => p.level))].map((level) => ({
  level,
  ids: challenges.filter((c) => PARTS.find((p) => p.id === c.module)?.level === level).map((c) => c.id),
}));

function show() {
  const list = document.createElement("dl");
  list.className = "stats";
  for (const { level, ids } of levels) if (ids.length > 0) list.append(stat(`Course: ${level}`, progress.solvedCount(ids), ids.length));
  if (practice.length > 0) list.append(stat("Practice", progress.solvedCount(practice.map((e) => e.id)), practice.length));
  $("progress-stats").replaceChildren(list);

  const all = { level: "Complete course", ids: challenges.map((c) => c.id) };
  $("certificates").replaceChildren(
    ...[...levels, all].filter((l) => l.ids.length > 0).map(({ level, ids }) => {
      const li = document.createElement("li");
      const name = document.createElement("strong");
      name.textContent = level;
      li.append(name);
      const solved = progress.solvedCount(ids);
      if (solved < ids.length) {
        const todo = document.createElement("span");
        todo.className = "muted";
        todo.textContent = `${ids.length - solved} ${ids.length - solved === 1 ? "challenge" : "challenges"} to go`;
        li.append(todo);
      } else {
        const label = document.createElement("label");
        label.textContent = "Your name ";
        const input = document.createElement("input");
        input.type = "text";
        input.autocomplete = "name";
        input.maxLength = 60;
        label.append(input);
        const button = document.createElement("button");
        button.type = "button";
        button.textContent = "Print or save as PDF";
        button.addEventListener("click", () => {
          if (input.value.trim() === "") return input.focus();
          printCertificate({ name: input.value.trim(), level, count: ids.length, date: progress.lastSolved(ids) });
        });
        li.append(label, button);
      }
      return li;
    }),
  );
}
keepShowing(progress, show);

const status = (text: string) => ($("move-status").textContent = text);

$("export").addEventListener("click", () => {
  const url = URL.createObjectURL(new Blob([writeExport(localStorage)], { type: "application/json" }));
  const a = document.createElement("a");
  a.href = url;
  a.download = `learnbash-progress-${new Date().toISOString().slice(0, 10)}.json`;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 10_000);
  status("Saved. Open the file on this page in your other browser.");
});

$<HTMLInputElement>("import").addEventListener("change", async (e) => {
  const input = e.target as HTMLInputElement;
  const file = input.files?.[0];
  input.value = "";
  if (!file) return;
  try {
    const { solved, scriptsLeftOut: left } = readExport(localStorage, await file.text());
    progress.reload();
    show();
    status(
      `Done: ${solved} solved ${solved === 1 ? "exercise" : "exercises"} in the file, combined with what was here.` +
        (left > 0 ? ` ${left === 1 ? "One script" : `${left} scripts`} didn't fit into this browser's storage and ${left === 1 ? "is" : "are"} only in the file: keep it.` : ""),
    );
  } catch (err) {
    status((err as Error).message);
  }
});

const saveButton = $<HTMLButtonElement>("save-offline");
const reportOffline = (text: string) => ($("offline-status").textContent = text);
const ALL_SAVED = "Saved. The whole site works in this browser without a connection.";

/** What is saved for offline use, and what can be. */
async function showOffline() {
  const [now, saved] = await Promise.all([offlineList().catch(() => undefined), savedList().catch(() => undefined)]);
  const old = now !== undefined && saved !== undefined && !upToDate(saved, now);
  if (now) $("offline-size").textContent = ` (about ${Math.ceil(now.bytes / 1e6)} MB)`;
  $("offline").hidden = !now && !saved;
  saveButton.hidden = !now; // no connection
  saveButton.disabled = false;
  saveButton.textContent = old ? "Update the saved copy" : "Save for offline use";
  reportOffline(old ? "The copy saved here is from an earlier version of the site. It still works, and you can save the present one in its place." : saved ? ALL_SAVED : "");
}

if (canSaveOffline()) {
  void showOffline();
  saveButton.addEventListener("click", async () => {
    saveButton.disabled = true;
    try {
      await saveOffline((done, total) => reportOffline(`Saving… ${Math.floor((100 * done) / total)}%`));
      reportOffline(ALL_SAVED);
    } catch (e) {
      console.error(e);
      const saved = await savedList().catch(() => undefined);
      reportOffline(`That didn't work. There may not be enough space, or the connection was lost.${saved ? " The copy from before is still there." : ""}`);
      saveButton.disabled = false;
    }
  });
} else {
  $("offline").hidden = true;
}

const forget = $<HTMLButtonElement>("forget");
let armed = false;
forget.addEventListener("click", () => {
  if (!armed) {
    armed = true;
    forget.textContent = "Click again to delete everything";
    setTimeout(() => {
      armed = false;
      forget.textContent = "Delete my progress";
    }, 5000);
    return;
  }
  for (const key of Object.keys(localStorage)) if (key.startsWith("learnbash:")) localStorage.removeItem(key);
  if ("caches" in window)
    void caches
      .keys()
      .then((names) => Promise.all(names.filter((n) => n.startsWith("learnbash-")).map((n) => caches.delete(n))))
      .then(() => (canSaveOffline() ? showOffline() : undefined));
  progress.reload();
  show();
  forget.disabled = true;
  forget.textContent = "Deleted";
});
pageDrawn();
