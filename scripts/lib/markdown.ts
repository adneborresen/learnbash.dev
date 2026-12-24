// Markdown to HTML for challenges and pages, at build time. Code blocks are
// coloured here, so the browser needs no code for it.
import { Marked } from "marked";
import { escapeHtml, highlightBash } from "../../src/site/highlight.ts";

export const HTML_COMMENT = /<!--[\s\S]*?-->/g;
const BASH = new Set(["sh", "bash", "shell", "run"]);

/** A code block; `file` is shown above it as the name of the file it belongs to. */
export function codeBlock(code: string, language = "", file?: string): string {
  const body = BASH.has(language) ? highlightBash(code) : escapeHtml(code);
  const title = file ? `<p class="code-file">${escapeHtml(file)}</p>` : "";
  // tabindex: a wide block scrolls sideways, also with the keyboard.
  return `${title}<pre tabindex="0"${language ? ` class="lang-${escapeHtml(language)}"` : ""}><code>${body}\n</code></pre>\n`;
}

/** "Quoting and spaces" → "quoting-and-spaces": the id of a heading. */
export function headingId(text: string): string {
  return text
    .toLowerCase()
    .replace(/<[^>]*>|&#?[a-z0-9]+;/g, "")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

const marked = new Marked({
  renderer: {
    code({ text, lang }) {
      return codeBlock(text, lang?.split(/\s/)[0]);
    },
    codespan({ text }) {
      // Short code stays on one line: "-n" would otherwise break after the dash.
      return `<code${text.length <= 24 ? ' class="nw"' : ""}>${escapeHtml(text)}</code>`;
    },
    table(token) {
      // Same as marked's own, in a box that scrolls sideways on phones, also with the keyboard.
      // The empty corner above the names of the rows isn't a heading, so it's an ordinary cell.
      const row = (cells: typeof token.header, tag: string) =>
        `<tr>${cells.map((c) => (c.text ? `<${tag}>${this.parser.parseInline(c.tokens)}</${tag}>` : "<td></td>")).join("")}</tr>\n`;
      return `<div class="table-wrap" tabindex="0"><table>\n<thead>\n${row(token.header, "th")}</thead>\n<tbody>\n${token.rows.map((r) => row(r, "td")).join("")}</tbody>\n</table></div>\n`;
    },
  },
});

export function renderMarkdown(markdown: string): string {
  return marked.parse(markdown.replace(HTML_COMMENT, ""), { async: false });
}
