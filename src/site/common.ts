// What every page needs: the shared styles and the search button.
import "./site.css";

/** The page has drawn its parts: what waited for them in .drawing appears (site.css). */
export const pageDrawn = () => document.body.classList.remove("drawing");

async function openSearch() {
  try {
    const { showSearch } = await import("./search.ts");
    showSearch();
  } catch (e) {
    // No connection, or the site has been updated since this page was opened.
    console.error(e);
    const dialog = document.createElement("dialog");
    dialog.innerHTML = `<p>The search couldn't be loaded. Check your connection and reload the page.</p><form method="dialog"><button type="submit">OK</button></form>`;
    dialog.addEventListener("close", () => dialog.remove());
    document.body.append(dialog);
    dialog.showModal();
  }
}

// Keeps downloads (above all Linux) in this browser; see scripts/service-worker.js.
if (import.meta.env.PROD && "serviceWorker" in navigator) {
  addEventListener("load", () => void navigator.serviceWorker.register("/sw.js").catch(() => {}));
}

for (const button of document.querySelectorAll<HTMLElement>("[data-search]")) {
  button.addEventListener("click", () => void openSearch());
  // The list of all pages is large: fetch it as soon as somebody reaches for the button.
  for (const event of ["pointerenter", "focus"]) button.addEventListener(event, () => void import("./search.ts").then((m) => m.loadEntries()).catch(() => {}), { once: true });
}

document.addEventListener("keydown", (e) => {
  // "/" opens the search, unless someone is typing (also in the terminal).
  if (e.key !== "/" || e.ctrlKey || e.metaKey || e.altKey) return;
  const target = e.target as HTMLElement | null;
  if (target?.closest("input, textarea, select, [contenteditable], dialog, .xterm")) return;
  e.preventDefault();
  void openSearch();
});
