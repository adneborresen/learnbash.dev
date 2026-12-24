// The practice page: a list in the page itself, filtered here.
import { pageDrawn } from "../site/common.ts";
import "./hub.css";
import practice from "virtual:practice-index";
import { LEVELS } from "../content/practice.ts";
import { keepShowing, markSolved } from "../site/exercise-list.ts";
import { ProgressStore } from "../site/progress.ts";
import { ofTheDay } from "../site/of-the-day.ts";
import { practiceUrl } from "../site/routes.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;
const progress = new ProgressStore();
const today = ofTheDay(practice);
if (today) {
  $("today").hidden = false;
  const link = $<HTMLAnchorElement>("today-link");
  link.href = practiceUrl(today.id);
  link.textContent = today.title;
}

const level = $<HTMLSelectElement>("level");
const topic = $<HTMLSelectElement>("topic");
const hideSolved = $<HTMLInputElement>("hide-solved");
for (const l of LEVELS) level.append(new Option(l, l));
for (const t of [...new Set(practice.flatMap((e) => e.topics))].sort()) topic.append(new Option(t, t));

function filter() {
  let shown = 0;
  for (const section of document.querySelectorAll<HTMLElement>("section.kind")) {
    let inSection = 0;
    for (const li of section.querySelectorAll<HTMLLIElement>("li[data-id]")) {
      const matches =
        (level.value === "" || li.dataset.level === level.value) &&
        (topic.value === "" || li.dataset.topics!.split(",").includes(topic.value)) &&
        !(hideSolved.checked && li.classList.contains("solved"));
      li.hidden = !matches;
      if (matches) inSection++;
    }
    section.hidden = inSection === 0;
    shown += inSection;
  }
  const solved = progress.solvedCount(practice.map((e) => e.id));
  $("practice-summary").textContent =
    shown === 0 ? "No exercise matches." : `${shown === practice.length ? practice.length : `${shown} of ${practice.length}`} exercises${solved > 0 ? `, ${solved} solved` : ""}.`;
  $<HTMLButtonElement>("surprise").disabled = shown === 0;
}
for (const control of [level, topic, hideSolved]) control.addEventListener("change", filter);
$("filters").addEventListener("submit", (e) => e.preventDefault());
keepShowing(progress, () => {
  markSolved(progress);
  if (today) $("today-note").textContent = progress.isSolved(today.id) ? "✔ Solved. There is a new one tomorrow." : `${today.level} · ${today.topics.join(", ")}`;
  filter();
});
pageDrawn();
// After Back, the browser fills in the boxes again only now.
addEventListener("pageshow", filter);

$("surprise").addEventListener("click", () => {
  const items = [...document.querySelectorAll<HTMLLIElement>("section.kind li[data-id]")].filter((li) => !li.hidden);
  const open = items.filter((li) => !li.classList.contains("solved"));
  const pool = open.length > 0 ? open : items;
  location.assign(practiceUrl(pool[Math.floor(Math.random() * pool.length)].dataset.id!));
});
