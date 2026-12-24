// Colours Bash code. Used at build time for code in the pages and in the
// browser for the editor, so both look the same. It reads the text the way
// Bash splits it (quotes, comments, words) but doesn't check it: anything it
// doesn't recognise is left plain.

export type TokenKind = "comment" | "string" | "variable" | "keyword" | "command" | "option" | "operator" | "plain";
export interface Token {
  kind: TokenKind;
  text: string;
}

const KEYWORDS = new Set([
  "if", "then", "elif", "else", "fi", "for", "while", "until", "do", "done", "case", "esac", "in", "select",
  "function", "time", "[[", "]]", "{", "}", "!",
]);
/** After these, the next word is a command again. */
const BEFORE_COMMAND = new Set(["if", "then", "elif", "else", "while", "until", "do", "time", "!", "{", "function"]);
const WORD_END = /[\s;&|<>()]/;

/** The end of a $variable, ${...}, $(...) or $((...)) starting at `i`; `i` if there is none. */
function expansionEnd(code: string, i: number): number {
  const next = code[i + 1];
  if (next === "(" || next === "{") {
    const close = next === "(" ? ")" : "}";
    let depth = 0;
    for (let j = i + 1; j < code.length; j++) {
      if (code[j] === "\\") j++;
      else if (code[j] === next) depth++;
      else if (code[j] === close && --depth === 0) return j + 1;
    }
    return code.length;
  }
  const m = /^\$(?:[A-Za-z_]\w*|[0-9@*#?$!-])/.exec(code.slice(i, i + 80));
  return m ? i + m[0].length : i;
}

export function tokenize(code: string): Token[] {
  const out: Token[] = [];
  const push = (kind: TokenKind, text: string) => {
    if (text === "") return;
    const last = out[out.length - 1];
    if (last && last.kind === kind) last.text += text;
    else out.push({ kind, text });
  };
  let i = 0;
  let expectCommand = true;
  let heredocs: Array<{ end: string; raw: boolean }> = [];

  /** A double-quoted string or here-document text: plain with expansions coloured. */
  const quoted = (text: string) => {
    let start = 0;
    for (let j = 0; j < text.length; j++) {
      if (text[j] === "\\") { j++; continue; }
      if (text[j] !== "$") continue;
      const end = expansionEnd(text, j);
      if (end === j) continue;
      push("string", text.slice(start, j));
      push("variable", text.slice(j, end));
      start = end;
      j = end - 1;
    }
    push("string", text.slice(start));
  };

  while (i < code.length) {
    const ch = code[i];
    if (ch === "\n") {
      push("plain", ch);
      i++;
      expectCommand = true;
      for (const doc of heredocs) {
        // Up to and including the line with the end word.
        let j = i;
        while (j < code.length) {
          const lineEnd = code.indexOf("\n", j) < 0 ? code.length : code.indexOf("\n", j);
          const isEnd = code.slice(j, lineEnd).trim() === doc.end;
          if (isEnd) break;
          j = Math.min(code.length, lineEnd + 1);
        }
        if (doc.raw) push("string", code.slice(i, j));
        else quoted(code.slice(i, j));
        i = j;
        if (i < code.length) {
          const lineEnd = code.indexOf("\n", i) < 0 ? code.length : code.indexOf("\n", i);
          push("operator", code.slice(i, lineEnd));
          i = lineEnd;
        }
      }
      heredocs = [];
      continue;
    }
    if (/\s/.test(ch)) { push("plain", ch); i++; continue; }
    if (ch === "#" && (i === 0 || WORD_END.test(code[i - 1]))) {
      const end = code.indexOf("\n", i) < 0 ? code.length : code.indexOf("\n", i);
      push("comment", code.slice(i, end));
      i = end;
      continue;
    }
    const heredoc = /^<<-?\s*(["']?)([A-Za-z_]\w*)\1/.exec(code.slice(i, i + 60));
    if (heredoc && code[i + 2] !== "<") {
      heredocs.push({ end: heredoc[2], raw: heredoc[1] !== "" });
      push("operator", heredoc[0]);
      i += heredoc[0].length;
      continue;
    }
    if (/[;&|<>()]/.test(ch)) {
      push("operator", ch);
      if (!/[<>]/.test(ch)) expectCommand = true;
      if (/[<>]/.test(ch) || (ch === "&" && /[<>]/.test(code[i + 1] ?? ""))) expectCommand = false;
      i++;
      continue;
    }
    // A word: pieces of plain text, quotes and expansions.
    const start = i;
    const pieces: Array<() => void> = [];
    let plain = "";
    let onlyPlain = true;
    const flush = () => {
      const text = plain;
      if (text) pieces.push(() => push("plain", text));
      plain = "";
    };
    while (i < code.length && !WORD_END.test(code[i])) {
      const c = code[i];
      if (c === "\\") { plain += code.slice(i, i + 2); i += 2; continue; }
      if (c === "'" || (c === "$" && code[i + 1] === "'")) {
        flush();
        const open = c === "$" ? i + 2 : i + 1;
        let end = code.indexOf("'", open);
        while (c === "$" && end > 0 && code[end - 1] === "\\") end = code.indexOf("'", end + 1);
        const text = code.slice(i, end < 0 ? code.length : end + 1);
        pieces.push(() => push("string", text));
        i += text.length;
        onlyPlain = false;
        continue;
      }
      if (c === '"') {
        flush();
        let j = i + 1;
        while (j < code.length && code[j] !== '"') {
          if (code[j] === "\\") j += 2;
          else if (code[j] === "$") j = Math.max(j + 1, expansionEnd(code, j));
          else j++;
        }
        const text = code.slice(i, Math.min(code.length, j + 1));
        pieces.push(() => quoted(text));
        i += text.length;
        onlyPlain = false;
        continue;
      }
      if (c === "$") {
        const end = expansionEnd(code, i);
        if (end > i) {
          flush();
          const text = code.slice(i, end);
          pieces.push(() => push("variable", text));
          i = end;
          onlyPlain = false;
          continue;
        }
      }
      plain += c;
      i++;
    }
    const word = code.slice(start, i);
    if (i === start) { push("plain", code[i]); i++; continue; } // never get stuck
    if (onlyPlain && KEYWORDS.has(word) && (expectCommand || ["in", "]]", "do", "then"].includes(word))) {
      push("keyword", word);
      expectCommand = BEFORE_COMMAND.has(word);
      continue;
    }
    const assignment = /^[A-Za-z_]\w*(\[[^\]]*\])?\+?=/.exec(word);
    if (assignment && expectCommand) {
      push("variable", assignment[0].replace(/\+?=$/, ""));
      push("operator", /\+?=$/.exec(assignment[0])![0]);
      i = start + assignment[0].length;
      // The value: coloured as an ordinary word, then a command may still follow.
      if (code[i] === "(") { push("operator", "("); i++; expectCommand = false; continue; }
      if (i < code.length && !WORD_END.test(code[i])) {
        const valueStart = i;
        while (i < code.length && !WORD_END.test(code[i])) {
          if (code[i] === "\\") i += 2;
          else if (code[i] === "'") i = code.indexOf("'", i + 1) < 0 ? code.length : code.indexOf("'", i + 1) + 1;
          else if (code[i] === '"') {
            i++;
            while (i < code.length && code[i] !== '"') i = code[i] === "\\" ? i + 2 : code[i] === "$" ? Math.max(i + 1, expansionEnd(code, i)) : i + 1;
            i++;
          } else if (code[i] === "$") i = Math.max(i + 1, expansionEnd(code, i));
          else i++;
        }
        const value = code.slice(valueStart, i);
        if (value.startsWith("'")) push("string", value);
        else if (/["$]/.test(value)) quoted(value);
        else push("plain", value);
      }
      continue;
    }
    if (expectCommand && onlyPlain) {
      push("command", word);
      expectCommand = false;
      continue;
    }
    if (onlyPlain && /^-{1,2}[A-Za-z0-9]/.test(word)) push("option", word);
    else {
      flush();
      for (const emit of pieces) emit();
    }
    expectCommand = false;
  }
  return out;
}

export const escapeHtml = (s: string): string =>
  s.replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]!);

export function highlightBash(code: string): string {
  return tokenize(code)
    .map(({ kind, text }) => (kind === "plain" ? escapeHtml(text) : `<span class="t-${kind}">${escapeHtml(text)}</span>`))
    .join("");
}
