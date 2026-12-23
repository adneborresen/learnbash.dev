// What every page needs: the shared styles and the search button.
import "./site.css";

async function openSearch() {
  const { showSearch } = await import("./search.ts");
  showSearch();
}

for (const button of document.querySelectorAll<HTMLElement>("[data-search]")) button.addEventListener("click", () => void openSearch());

document.addEventListener("keydown", (e) => {
  // "/" opens the search, unless someone is typing (also in the terminal).
  if (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey) return;
  const target = e.target as HTMLElement | null;
  if (target?.closest("input, textarea, select, [contenteditable], dialog, .xterm")) return;
  e.preventDefault();
  void openSearch();
});
