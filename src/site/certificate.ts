// A certificate to print or save as PDF, made in the page itself: the name
// that's typed never leaves the browser.
import "./certificate.css";

export interface Certificate {
  name: string;
  level: string;
  count: number;
  date: Date;
}

export function printCertificate({ name, level, count, date }: Certificate): void {
  document.getElementById("certificate-sheet")?.remove();
  const sheet = document.createElement("div");
  sheet.id = "certificate-sheet";
  const add = (tag: string, text: string, className = "") => {
    const e = document.createElement(tag);
    e.textContent = text;
    e.className = className;
    sheet.append(e);
  };
  add("p", "learnbash.dev", "brand");
  add("h1", level === "Complete course" ? "Bash and Linux: complete course" : `Bash and Linux: ${level}`);
  add("p", "This is to record that");
  add("p", name, "name");
  add("p", `solved all ${count} challenges${level === "Complete course" ? " of the course" : ` of the level ${level}`} on a real Linux command line.`);
  add("p", date.toLocaleDateString("en-GB", { day: "numeric", month: "long", year: "numeric" }), "date");
  add("p", "A personal record of practice, not an examination.", "note");
  document.body.append(sheet);
  print();
}
