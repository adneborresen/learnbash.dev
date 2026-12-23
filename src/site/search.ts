// The search dialog: opened with the button in the header or the "/" key.
import "./search.css";
import { respell, searchPages, type SearchEntry } from "./search-rank.ts";

let dialog: HTMLDialogElement | undefined;
let entries: SearchEntry[] | undefined;

export async function loadEntries(): Promise<void> {
  entries ??= (await import("virtual:search-index")).default;
}

function build(): HTMLDialogElement {
  const d = document.createElement("dialog");
  d.className = "search";
  d.setAttribute("aria-label", "Search learnbash.dev");
  d.innerHTML = `<form method="dialog">
      <input type="search" role="combobox" aria-expanded="true" aria-controls="search-results" aria-label="Search commands, guides and challenges"
        placeholder="A command, a symbol, an error message…" autocomplete="off" autocapitalize="off" autocorrect="off" spellcheck="false">
      <button type="submit" aria-label="Esc: close the search">Esc</button>
    </form>
    <ul id="search-results" role="listbox" aria-label="Results"></ul>
    <p class="search-note" role="status"></p>`;
  document.body.append(d);
  const input = d.querySelector("input")!;
  const list = d.querySelector("ul")!;
  const note = d.querySelector<HTMLElement>(".search-note")!;
  let selected = 0;

  const select = (index: number) => {
    const items = [...list.querySelectorAll("a")];
    if (items.length === 0) return input.removeAttribute("aria-activedescendant");
    selected = (index + items.length) % items.length;
    items.forEach((item, i) => item.setAttribute("aria-selected", String(i === selected)));
    input.setAttribute("aria-activedescendant", items[selected].id);
    items[selected].scrollIntoView({ block: "nearest" });
  };

  const update = () => {
    const query = input.value.trim();
    const results = entries ? searchPages(entries, query) : [];
    list.replaceChildren(
      ...results.map((r, i) => {
        const li = document.createElement("li");
        li.setAttribute("role", "none");
        const a = document.createElement("a");
        a.id = `search-result-${i}`;
        a.setAttribute("role", "option");
        a.href = r.url;
        a.tabIndex = -1;
        const title = document.createElement("strong");
        title.textContent = r.title;
        const kind = document.createElement("span");
        kind.className = "kind";
        kind.textContent = r.kind;
        const text = document.createElement("span");
        text.className = "text";
        text.textContent = r.text;
        a.append(title, kind, text);
        li.append(a);
        li.addEventListener("pointermove", () => selected !== i && select(i));
        return li;
      }),
    );
    const meant = entries && respell(entries, query);
    note.textContent = !entries ? "Loading…" : query === "" ? "Try: grep, $?, permission denied, loop over files" : results.length === 0 ? "Nothing found. Try another word, or fewer." : meant ? `Results for “${meant}”, not for “${query}”.` : "";
    select(0);
  };

  input.addEventListener("input", update);
  input.addEventListener("keydown", (e) => {
    if (e.key === "ArrowDown") select(selected + 1);
    else if (e.key === "ArrowUp") select(selected - 1);
    else if (e.key === "Enter") {
      const link = list.querySelectorAll("a")[selected];
      if (link) location.assign(link.href);
    } else return;
    e.preventDefault();
  });
  // A click on the dimmed page around the dialog closes it.
  d.addEventListener("click", (e) => {
    if (e.target === d) d.close();
  });
  list.addEventListener("click", (e) => {
    if ((e.target as HTMLElement).closest("a")) d.close(); // a link to this same page
  });

  update();
  void loadEntries().then(update, () => (note.textContent = "The search couldn't be loaded. Check your connection and reload the page."));
  return d;
}

export function showSearch(): void {
  dialog ??= build();
  if (!dialog.open) dialog.showModal();
  dialog.querySelector("input")!.select();
}
