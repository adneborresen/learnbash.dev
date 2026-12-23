// The reference and guides index: static lists, with a filter on the first.
import "../site/common.ts";
import "./hub.css";

const input = document.getElementById("filter") as HTMLInputElement | null;

function filter(input: HTMLInputElement) {
  const words = input.value.toLowerCase().split(/\s+/).filter(Boolean);
  let shown = 0;
  for (const list of document.querySelectorAll<HTMLElement>(".doc-list")) {
    let inList = 0;
    for (const item of list.children as HTMLCollectionOf<HTMLElement>) {
      const text = `${item.textContent} ${item.querySelector("a")!.pathname}`.toLowerCase();
      item.hidden = !words.every((w) => text.includes(w));
      if (!item.hidden) inList++;
    }
    list.hidden = inList === 0;
    const heading = list.previousElementSibling as HTMLElement | null;
    if (heading?.classList.contains("category")) heading.hidden = inList === 0;
    shown += inList;
  }
  document.getElementById("no-match")!.hidden = shown > 0;
}

if (input) {
  input.addEventListener("input", () => filter(input));
  filter(input); // the browser may have kept the text from the last visit
}
