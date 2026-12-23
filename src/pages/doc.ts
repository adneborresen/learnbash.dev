// A document: a command, a piece of syntax, an error message or a guide. The
// page itself is static; the Run buttons type an example into a real Linux
// terminal that opens at the bottom of the page.
import "../site/common.ts";
import "./doc.css";
import { Drawer } from "../site/drawer.ts";
import { setUpReport } from "./feedback-form.ts";

const $ = <T extends HTMLElement = HTMLElement>(id: string) => document.getElementById(id) as T;

setUpReport($("main").dataset.doc!);
const drawer = new Drawer($("main").dataset.setup || undefined, $("open-terminal"));

for (const button of document.querySelectorAll<HTMLButtonElement>("button.run")) {
  button.addEventListener("click", () => {
    drawer.type(button.dataset.run!, button);
    // Keep the example in view above the terminal.
    requestAnimationFrame(() => {
      const example = button.closest(".example")!;
      if (example.getBoundingClientRect().bottom > drawer.element.getBoundingClientRect().top) {
        example.scrollIntoView({ block: "center", behavior: "smooth" });
      }
    });
  });
}

// Copy buttons: on every example, and on blocks that can't be run here.
const status = document.createElement("p");
status.className = "visually-hidden";
status.setAttribute("role", "status");
$("main").append(status);
for (const pre of navigator.clipboard ? document.querySelectorAll<HTMLElement>(".doc pre:not(.output, .usage)") : []) {
  let box = pre.closest<HTMLElement>(".example");
  if (!box) {
    box = document.createElement("div");
    box.className = "example";
    pre.replaceWith(box);
    box.append(pre);
  }
  const button = document.createElement("button");
  button.type = "button";
  button.className = "copy";
  button.textContent = "Copy";
  button.addEventListener("click", async () => {
    const done = await navigator.clipboard.writeText(pre.textContent!.trimEnd()).then(() => true, () => false);
    button.textContent = done ? "Copied" : "Failed";
    status.textContent = done ? "Copied" : "The browser didn't allow copying.";
    setTimeout(() => {
      button.textContent = "Copy";
      status.textContent = "";
    }, 1500);
  });
  box.append(button);
}

$("open-terminal").addEventListener("click", () => {
  void drawer.open().then((m) => {
    // Loading takes a while: not away from what the learner has gone to since then.
    if ([$("open-terminal"), document.body, null].includes(document.activeElement as HTMLElement | null)) m?.view.focus();
  });
});
