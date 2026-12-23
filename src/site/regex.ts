// Regular expressions as grep, sed and Bash read them (POSIX with GNU's
// additions), for the tester on /regex/. JavaScript's own RegExp is another
// dialect: \d, (?: ) and *? don't exist here, and of several possible matches
// at one place, these programs take the longest. tests/regex.test.ts compares
// this file with the real grep and sed. (In deeply nested patterns, GNU has
// oddities of its own, which aren't copied.) Where they disagree about a faulty
// pattern (grep is more lenient), it's an error here.

/** "extended": grep -E, sed -E, awk, [[ =~ ]]. "basic": grep and sed without -E. */
export type Flavour = "extended" | "basic";

interface Span {
  from: number;
  to: number;
}
export type Node = Span &
  (
    | { type: "char"; char: string }
    | { type: "any" }
    | { type: "set"; negated: boolean; items: SetItem[] }
    | { type: "anchor"; kind: AnchorKind }
    | { type: "group"; index: number; node: Node }
    | { type: "repeat"; node: Node; min: number; max: number }
    | { type: "backref"; index: number }
    | { type: "concat"; nodes: Node[] }
    | { type: "alt"; nodes: Node[] }
  );
type SetItem = { chars: string } | { range: [string, string] } | { named: string };
type AnchorKind = "start" | "end" | "edge" | "no-edge" | "word-start" | "word-end";

export interface Regex {
  source: string;
  flavour: Flavour;
  node: Node;
  groups: number;
  backrefs: boolean;
  /** Letters with a backslash that mean nothing special here, such as \d. */
  strayEscapes: string[];
}

/** What grep would say about the pattern, in words for a learner. */
export class RegexError extends Error {}

/** What grep and sed on Linux count to each class (compared with glibc for all characters below U+3000). */
const CLASSES: Record<string, { test: RegExp; words: string }> = {
  alpha: { test: /(?![0-9])[\p{Alphabetic}\p{Nd}]/u, words: "a letter" },
  digit: { test: /[0-9]/, words: "a digit" },
  alnum: { test: /[\p{Alphabetic}\p{Nd}]/u, words: "a letter or digit" },
  upper: { test: /\p{Lu}/u, words: "an upper-case letter" },
  lower: { test: /\p{Ll}/u, words: "a lower-case letter" },
  space: { test: /[\t-\r \u1680\u2000-\u2006\u2008-\u200a\u2028\u2029\u205f]/, words: "a space, tab or other gap" },
  blank: { test: /[\t \u1680\u2000-\u2006\u2008-\u200a\u205f]/, words: "a space or tab" },
  punct: { test: /[!-/:-@[-`{-~]|[\p{P}\p{S}]/u, words: "a punctuation mark" },
  xdigit: { test: /[0-9A-Fa-f]/, words: "a hexadecimal digit" },
  cntrl: { test: /[\u0000-\u001f\u007f]/, words: "a control character" },
  print: { test: /[^\u0000-\u001f\u007f]/, words: "a visible character or a space" },
  graph: { test: /[^\u0000-\u0020\u007f]/, words: "a visible character" },
};
const WORD: SetItem[] = [{ named: "alnum" }, { chars: "_" }];
const MAX_REPEAT = 32767;

class Parser {
  /** Code points, so that an emoji is one character, as for grep in a UTF-8 terminal. */
  private s: string[];
  private pos = 0;
  private open = 0;
  private closed = new Set<number>();
  groups = 0;
  backrefs = false;
  strayEscapes: string[] = [];
  private ext: boolean;

  constructor(source: string, flavour: Flavour) {
    this.s = [...source];
    this.ext = flavour === "extended";
  }

  parse(): Node {
    const node = this.alternatives();
    if (this.pos < this.s.length) {
      throw new RegexError(this.ext ? "This ) has no opening one. grep -E and Bash take it for an ordinary character, sed -E reports an error. For a real one, write \\)." : "\\) has no opening \\( in front. For a real parenthesis, leave out the backslash.");
    }
    return node;
  }

  private at(text: string, pos = this.pos): boolean {
    return text === this.s.slice(pos, pos + text.length).join("");
  }
  /** An operator that is written with a backslash in basic patterns, and without one in extended patterns. */
  private operator(sign: string, pos = this.pos): boolean {
    return this.at(this.ext ? sign : `\\${sign}`, pos);
  }
  private get signLength(): number {
    return this.ext ? 1 : 2;
  }

  private alternatives(): Node {
    const from = this.pos;
    // In each alternative, \1 can only mean parentheses of that alternative, or before all of them.
    const before = [...this.closed];
    const nodes = [this.sequence()];
    const all = new Set(this.closed);
    while (this.operator("|")) {
      this.pos += this.signLength;
      this.closed = new Set(before);
      nodes.push(this.sequence());
      for (const index of this.closed) all.add(index);
    }
    this.closed = all;
    return nodes.length === 1 ? nodes[0] : { type: "alt", nodes, from, to: this.pos };
  }

  private sequence(): Node {
    const from = this.pos;
    const nodes: Node[] = [];
    /** At the beginning, and after a place such as ^ or \b, there is nothing to repeat. */
    let first = true;
    while (this.pos < this.s.length && !this.operator("|") && !this.operator(")")) {
      if (first) this.nothingToRepeat();
      const atom = this.atom(nodes.length === 0);
      first = atom.type === "anchor";
      nodes.push(first ? atom : this.repeats(atom));
    }
    return nodes.length === 1 ? nodes[0] : { type: "concat", nodes, from, to: this.pos };
  }

  private nothingToRepeat(): void {
    const sign = this.repeatSign() ?? (this.operator("{") ? "{" : undefined);
    if (!sign || (!this.ext && sign !== "{")) return; // in basic patterns, an ordinary character
    if (this.ext && sign === "?" && this.s[this.pos - 1] === "(") {
      if (this.at("?:")) throw new RegexError("(?: … ) belongs to Perl, Python and JavaScript. Here, write plain parentheses.");
      throw new RegexError("(? … ) belongs to Perl, Python and JavaScript. Of these programs, only grep -P knows it.");
    }
    if (!this.ext) throw new RegexError("\\{ has nothing in front of it to repeat. For a real {, leave out the backslash.");
    if (sign === "*") throw new RegexError("* has nothing in front of it to repeat. If you mean any text, as with a wildcard, write .* here. For a real star, write \\*. (sed -E and Bash report an error. grep -E leaves the star out.)");
    throw new RegexError(`${sign} has nothing in front of it to repeat. sed -E and Bash report an error, and grep -E leaves it out. For a real one, write \\${sign}.`);
  }

  private repeatSign(): string | undefined {
    if (this.at("*")) return "*";
    for (const sign of ["+", "?"]) if (this.operator(sign)) return this.ext ? sign : `\\${sign}`;
    return undefined;
  }

  /** {3}, {2,}, {,5} or {2,5} at this place. */
  private interval(): { min: number; max: number; length: number } | undefined {
    if (!this.operator("{")) return undefined;
    const rest = this.s.slice(this.pos).join("");
    const m = (this.ext ? /^\{(\d*)(,?)(\d*)\}/ : /^\\\{(\d*)(,?)(\d*)\\\}/).exec(rest);
    if (!m || (m[1] === "" && m[2] === "")) {
      if (this.ext) throw new RegexError("After { belongs a number and a }, such as {3} or {2,5}. For a real {, write \\{. (Only grep -E would take it as it is.)");
      throw new RegexError(/\\\}/.test(rest) ? "Between \\{ and \\} belongs a number, or two with a comma, such as \\{2,5\\}." : "\\{ is never closed with \\}. For a real {, leave out the backslash.");
    }
    const min = Number(m[1] || 0);
    const max = m[2] ? (m[3] ? Number(m[3]) : Infinity) : min;
    if (max < min) throw new RegexError(`{${m[1]},${m[3]}}: the first number must not be larger than the second.`);
    if (min > MAX_REPEAT || (max !== Infinity && max > MAX_REPEAT)) throw new RegexError(`Not more than ${MAX_REPEAT} times is possible.`);
    return { min, max, length: m[0].length };
  }

  private repeats(node: Node): Node {
    for (;;) {
      const sign = this.repeatSign();
      const interval = sign ? undefined : this.interval();
      if (!sign && !interval) return node;
      this.pos += sign ? sign.length : interval!.length;
      const [min, max] = interval ? [interval.min, interval.max] : { "*": [0, Infinity], "+": [1, Infinity], "?": [0, 1] }[sign!.at(-1)!]!;
      node = { type: "repeat", node, min, max, from: node.from, to: this.pos };
      if (!this.ext && (this.at("*") || this.at("\\{"))) throw new RegexError("Two repeat signs in a row aren't possible without -E.");
    }
  }

  private atom(first: boolean): Node {
    const from = this.pos;
    const done = <T extends object>(node: T): T & Span => ({ ...node, from, to: this.pos });
    if (this.operator("(")) {
      this.pos += this.signLength;
      const index = ++this.groups;
      this.open++;
      const node = this.alternatives();
      if (!this.operator(")")) throw new RegexError(`${this.ext ? "(" : "\\("} is never closed. For a real parenthesis, ${this.ext ? "write \\(" : "leave out the backslash"}.`);
      this.pos += this.signLength;
      this.open--;
      this.closed.add(index);
      return done({ type: "group", index, node });
    }
    const c = this.s[this.pos++];
    if (c === ".") return done({ type: "any" });
    if (c === "[") {
      const set = this.set();
      return done(set);
    }
    if (c === "^" && (this.ext || first)) return done({ type: "anchor", kind: "start" });
    if (c === "$" && (this.ext || this.pos === this.s.length || this.operator(")") || this.operator("|"))) return done({ type: "anchor", kind: "end" });
    if (c !== "\\") return done({ type: "char", char: c });

    if (this.pos === this.s.length) throw new RegexError("A backslash at the end has nothing to act on. For a real one, write \\\\.");
    const e = this.s[this.pos++];
    switch (e) {
      case "w":
        return done({ type: "set", negated: false, items: WORD });
      case "W":
        return done({ type: "set", negated: true, items: WORD });
      case "s":
        return done({ type: "set", negated: false, items: [{ named: "space" }] });
      case "S":
        return done({ type: "set", negated: true, items: [{ named: "space" }] });
      case "b":
        return done({ type: "anchor", kind: "edge" });
      case "B":
        return done({ type: "anchor", kind: "no-edge" });
      case "<":
        return done({ type: "anchor", kind: "word-start" });
      case ">":
        return done({ type: "anchor", kind: "word-end" });
      case "`":
        return done({ type: "anchor", kind: "start" });
      case "'":
        return done({ type: "anchor", kind: "end" });
    }
    if (/[1-9]/.test(e)) {
      const index = Number(e);
      if (!this.closed.has(index)) throw new RegexError(`\\${e} repeats what the parentheses number ${e} matched. They have to be in front of it, and closed.`);
      this.backrefs = true;
      return done({ type: "backref", index });
    }
    if (/[a-zA-Z0]/.test(e)) this.strayEscapes.push(e);
    return done({ type: "char", char: e });
  }

  /** What follows a [ */
  private set(): { type: "set"; negated: boolean; items: SetItem[] } {
    const start = this.pos;
    const negated = this.at("^");
    if (negated) this.pos++;
    const items: SetItem[] = [];
    const never = () => new RegexError("[ is never closed with ]. For a real [, write \\[.");
    for (let first = true; ; first = false) {
      if (this.pos >= this.s.length) throw never();
      if (this.at("]") && !first) break;
      if (this.at("[:")) {
        const rest = this.s.slice(this.pos + 2).join("");
        const name = /^([^\]:]*):\]/.exec(rest)?.[1];
        if (name === undefined) {
          if (!rest.includes("]")) throw never();
        } else {
          if (!CLASSES[name]) throw new RegexError(`There is no class [:${name}:]. The names are ${Object.keys(CLASSES).join(", ")}.`);
          items.push({ named: name });
          this.pos += name.length + 4;
          continue;
        }
      }
      const char = this.member();
      // A - is a range between two characters, and an ordinary one in front of the ].
      if (this.at("-") && !this.at("-]") && this.pos + 1 < this.s.length) {
        this.pos++;
        if (this.at("[:")) throw new RegexError("A class such as [:digit:] can't be the end of a range.");
        const last = this.member();
        if (last.codePointAt(0)! < char.codePointAt(0)!) throw new RegexError(`${char}-${last} runs backwards: ${last} comes before ${char}.`);
        items.push({ range: [char, last] });
      } else items.push({ chars: char });
    }
    this.pos++;
    // grep itself refuses this common mistake.
    const whole = this.s.slice(start, this.pos - 1).join("");
    if (/^:.+:$/.test(whole)) throw new RegexError(`A class goes into a second pair of brackets: [[${whole}]].`);
    return { type: "set", negated, items };
  }

  /** One character in brackets, also in its long spelling [.x.] or [=x=]. */
  private member(): string {
    for (const [open, close] of [["[.", ".]"], ["[=", "=]"]]) {
      if (!this.at(open)) continue;
      if (this.at(close, this.pos + 3)) {
        this.pos += 5;
        return this.s[this.pos - 3];
      }
      throw new RegexError(`${open} … ${close} is too special for this page.`);
    }
    return this.s[this.pos++];
  }
}

export function parseRegex(source: string, flavour: Flavour): Regex {
  const parser = new Parser(source, flavour);
  const node = parser.parse();
  const { groups, backrefs, strayEscapes } = parser;
  return { source, flavour, node, groups, backrefs, strayEscapes };
}

// ---------------------------------------------------------------- matching

export interface Match {
  start: number;
  end: number;
  /** The text of \0, \1, …; undefined for parentheses that weren't used. */
  groups: Array<string | undefined>;
}

const isWord = (c: string | undefined) => c !== undefined && /[\p{Alphabetic}\p{Nd}_]/u.test(c);
/** Like sed and grep, and unlike JavaScript: a letter whose capital would be two letters, such as ß, stays as it is. */
const oneToOne = (change: (c: string) => string) => (text: string) => [...text].map((c) => ([...change(c)].length === 1 ? change(c) : c)).join("");
const toUpper = oneToOne((c) => c.toUpperCase());
const toLower = oneToOne((c) => c.toLowerCase());
const TOO_MANY = "This pattern has too many possibilities for this page to try.";

/** The matches in one line. Positions count characters (code points). */
class Matcher {
  private memo = new Map<Node, Map<string, Set<number>>>();
  private ordered = new Map<Node, Map<number, Set<number>>>();
  private steps = 0;
  private regex: Regex;
  private s: string[];
  private ignoreCase: boolean;
  /** When to give up, as performance.now() counts. */
  private until: number;

  constructor(regex: Regex, line: string[], ignoreCase: boolean, until: number) {
    this.regex = regex;
    this.s = line;
    this.ignoreCase = ignoreCase;
    this.until = until;
  }

  private checkTime(): void {
    if (performance.now() > this.until) throw new RegexError("This takes too long for this page.");
  }

  private forms(c: string): string[] {
    return this.ignoreCase ? [c, toLower(c), toUpper(c)] : [c];
  }

  private inSet(items: SetItem[], c: string): boolean {
    return this.forms(c).some((f) =>
      items.some((item) => {
        if ("chars" in item) return this.forms(item.chars).includes(f);
        if ("named" in item) return CLASSES[item.named].test.test(f);
        const code = f.codePointAt(0)!;
        return code >= item.range[0].codePointAt(0)! && code <= item.range[1].codePointAt(0)!;
      }),
    );
  }

  /** Whether a node that stands for one character, or for a place, fits at `pos`; the place behind it. */
  private single(node: Node, pos: number): number | undefined {
    const c = this.s[pos];
    switch (node.type) {
      case "char":
        return c !== undefined && this.forms(c).some((f) => this.forms(node.char).includes(f)) ? pos + 1 : undefined;
      case "any":
        return c !== undefined ? pos + 1 : undefined;
      case "set":
        return c !== undefined && this.inSet(node.items, c) !== node.negated ? pos + 1 : undefined;
      case "anchor": {
        const [before, after] = [isWord(this.s[pos - 1]), isWord(c)];
        const fits = {
          start: pos === 0,
          end: pos === this.s.length,
          edge: before !== after,
          "no-edge": before === after,
          "word-start": !before && after,
          "word-end": before && !after,
        }[node.kind];
        return fits ? pos : undefined;
      }
    }
    return undefined;
  }

  /** All places where a match of the node can end that begins at `pos`. (Not for back-references.) */
  private ends(node: Node, pos: number): Set<number> {
    switch (node.type) {
      case "group":
        return this.ends(node.node, pos);
      case "alt":
        return this.remember(node, `${pos}`, () => new Set(node.nodes.flatMap((n) => [...this.ends(n, pos)])));
      case "concat":
        return this.concatEnds(node, 0, pos);
      case "repeat":
        return this.repeatEnds(node, pos, node.min, node.max);
    }
    const end = this.single(node, pos);
    return end === undefined ? NOWHERE : new Set([end]);
  }

  private remember(node: Node, key: string, work: () => Set<number>): Set<number> {
    let known = this.memo.get(node);
    if (!known) this.memo.set(node, (known = new Map()));
    let ends = known.get(key);
    if (!ends) {
      this.checkTime();
      known.set(key, (ends = work()));
    }
    return ends;
  }

  private concatEnds(node: Node & { type: "concat" }, index: number, pos: number): Set<number> {
    if (index === node.nodes.length) return new Set([pos]);
    return this.remember(node, `${index} ${pos}`, () => {
      const all = new Set<number>();
      for (const middle of this.ends(node.nodes[index], pos)) for (const end of this.concatEnds(node, index + 1, middle)) all.add(end);
      return all;
    });
  }

  private repeatEnds(node: Node & { type: "repeat" }, pos: number, min: number, max: number): Set<number> {
    return this.remember(node, `${pos} ${min} ${max}`, () => {
      if (isSingle(node.node)) {
        const all = new Set<number>();
        for (let n = 0; ; n++) {
          if (n >= min) all.add(pos + n);
          if (n >= max || this.single(node.node, pos + n) === undefined) return all;
        }
      }
      const step = (places: Set<number>) => new Set([...places].flatMap((p) => [...this.ends(node.node, p)]));
      let places = new Set([pos]);
      for (let i = 0; i < min && places.size > 0; i++) {
        const next = step(places);
        if (next.size === places.size && [...next].every((p) => places.has(p))) break; // more rounds change nothing
        places = next;
      }
      const all = new Set(places);
      for (let i = min; i < max && places.size > 0; i++) {
        places = new Set([...step(places)].filter((p) => !all.has(p)));
        for (const p of places) all.add(p);
      }
      return all;
    });
  }

  /** The places where the node can end, in the order in which they're tried: repeats go on as long as they can, alternatives from left to right. */
  private tries(node: Node, pos: number): Set<number> {
    if (node.type === "group") return this.tries(node.node, pos);
    if (node.type !== "alt" && node.type !== "concat" && node.type !== "repeat") return this.ends(node, pos);
    if (node.type === "repeat" && isSingle(node.node)) return new Set([...this.ends(node, pos)].sort((a, b) => b - a));
    let known = this.ordered.get(node);
    if (!known) this.ordered.set(node, (known = new Map()));
    const places = known.get(pos);
    if (places) return places;
    const out = new Set<number>();
    known.set(pos, out);
    if (node.type === "alt") for (const n of node.nodes) for (const p of this.tries(n, pos)) out.add(p);
    else if (node.type === "concat") {
      const from = (i: number, p: number): void => {
        if (i === node.nodes.length) out.add(p);
        else for (const q of this.tries(node.nodes[i], p)) from(i + 1, q);
      };
      from(0, pos);
    } else {
      const seen = new Set<string>();
      const round = (i: number, p: number): void => {
        const key = `${Math.min(i, node.max === Infinity ? node.min : i)} ${p}`;
        if (seen.has(key)) return;
        seen.add(key);
        if (i < node.max) for (const q of this.tries(node.node, p)) if (this.another(node, i, p, q)) round(i + 1, q);
        if (i >= node.min) out.add(p);
      };
      round(0, pos);
    }
    return out;
  }

  /** Whether round number i may go from p to q: with * and +, a round without any text is only made if it's needed. */
  private another(node: Node & { type: "repeat" }, i: number, p: number, q: number): boolean {
    return q > p || i < node.min || node.max !== Infinity;
  }

  /** What the parentheses hold when the node covers exactly start to end. */
  private capture(node: Node, start: number, end: number, groups: Array<[number, number] | undefined>): void {
    switch (node.type) {
      case "group":
        this.capture(node.node, start, end, groups);
        groups[node.index] = [start, end];
        return;
      case "alt": {
        const fits = node.nodes.find((n) => this.ends(n, start).has(end));
        if (fits) this.capture(fits, start, end, groups);
        return;
      }
      case "concat": {
        let pos = start;
        for (const [i, part] of node.nodes.entries()) {
          const next = [...this.tries(part, pos)].find((p) => this.concatEnds(node, i + 1, p).has(end))!;
          this.capture(part, pos, next, groups);
          pos = next;
        }
        return;
      }
      case "repeat": {
        if (!hasGroup(node.node)) return;
        let pos = start;
        let held: typeof groups | undefined;
        for (let i = 0; i < node.max; i++) {
          const [min, max] = [Math.max(0, node.min - i - 1), node.max - i - 1];
          const next = [...this.tries(node.node, pos)].find((p) => this.another(node, i, pos, p) && this.repeatEnds(node, p, min, max).has(end));
          if (next === undefined) return;
          this.capture(node.node, pos, next, groups);
          // ([a-z]*){1,2}: a round without any text that isn't needed doesn't count. (glibc only does this for the first of them.)
          if (next > pos) held = [...groups];
          else if (held && (node.max === Infinity || i === node.min)) for (const k of groups.keys()) groups[k] = held[k];
          if (next === pos && node.max === Infinity) return;
          pos = next;
        }
      }
    }
  }

  /** With back-references, what fits depends on what was matched before: all ways are tried. */
  private tryAll(node: Node, pos: number, groups: Array<[number, number] | undefined>, next: (pos: number, groups: Array<[number, number] | undefined>) => void): void {
    if (++this.steps > 200_000) throw new RegexError(TOO_MANY);
    switch (node.type) {
      case "group":
        return this.tryAll(node.node, pos, groups, (end, g) => {
          const with_ = [...g];
          with_[node.index] = [pos, end];
          next(end, with_);
        });
      case "alt":
        for (const n of node.nodes) this.tryAll(n, pos, groups, next);
        return;
      case "concat": {
        const from = (i: number, p: number, g: typeof groups): void => (i === node.nodes.length ? next(p, g) : this.tryAll(node.nodes[i], p, g, (q, h) => from(i + 1, q, h)));
        return from(0, pos, groups);
      }
      case "repeat": {
        const round = (i: number, p: number, g: typeof groups): void => {
          if (i < node.max) this.tryAll(node.node, p, g, (q, h) => (this.another(node, i, p, q) ? round(i + 1, q, h) : undefined));
          if (i >= node.min) next(p, g);
        };
        return round(0, pos, groups);
      }
      case "backref": {
        const held = groups[node.index];
        if (!held) return;
        const length = held[1] - held[0];
        const same = this.s.slice(held[0], held[1]).every((c, i) => this.s[pos + i] !== undefined && this.forms(c).some((f) => this.forms(this.s[pos + i]).includes(f)));
        if (same) next(pos + length, groups);
        return;
      }
    }
    const end = this.single(node, pos);
    if (end !== undefined) next(end, groups);
  }

  /** The longest match that begins exactly here. */
  matchAt(start: number): Match | undefined {
    let end = -1;
    let groups: Array<[number, number] | undefined> = [];
    const { node, backrefs } = this.regex;
    if (backrefs) {
      this.tryAll(node, start, [], (e, g) => {
        if (e > end) [end, groups] = [e, g];
      });
    } else {
      for (const e of this.ends(node, start)) if (e > end) end = e;
      if (end >= 0) this.capture(node, start, end, groups);
    }
    if (end < 0) return undefined;
    const text = (span?: [number, number]) => span && this.s.slice(...span).join("");
    return { start, end, groups: Array.from({ length: this.regex.groups + 1 }, (_, i) => text(i === 0 ? [start, end] : groups[i])) };
  }

  /** The first match from `pos` on. */
  find(pos: number): Match | undefined {
    const first = this.regex.backrefs ? undefined : firstRepeat(this.regex.node);
    try {
      for (let start = pos; start <= this.s.length; start++) {
        this.checkTime();
        const match = this.matchAt(start);
        if (match) return match;
        // .*; doesn't fit from here on. Then it doesn't fit from any later place in the same .* either.
        if (first) while (this.single(first, start) !== undefined) start++;
      }
    } catch (error) {
      // Too deep for the browser: a RangeError, or an InternalError in Firefox.
      if (error instanceof RangeError || (error as Error).name === "InternalError") throw new RegexError(TOO_MANY);
      throw error;
    }
    return undefined;
  }
}
const NOWHERE = new Set<number>();
const isSingle = (node: Node) => node.type === "char" || node.type === "any" || node.type === "set";

/** If the pattern begins with .* or [a-z]+ (without an upper limit): the part that is repeated. */
function firstRepeat(node: Node): Node | undefined {
  if (node.type === "group") return firstRepeat(node.node);
  if (node.type === "concat") return node.nodes.length > 0 ? firstRepeat(node.nodes[0]) : undefined;
  return node.type === "repeat" && node.max === Infinity && isSingle(node.node) ? node.node : undefined;
}

function hasGroup(node: Node): boolean {
  if (node.type === "group") return true;
  if (node.type === "repeat") return hasGroup(node.node);
  return (node.type === "alt" || node.type === "concat") && node.nodes.some(hasGroup);
}

/** The matches in a line, as `grep -o` prints them, and whether the line matches at all (also when only an empty text fits). Gives up with a RegexError at the time `until`. */
export function matchLine(regex: Regex, line: string, ignoreCase = false, until = Infinity): { matches: Match[]; found: boolean } {
  const chars = [...line];
  const matcher = new Matcher(regex, chars, ignoreCase, until);
  const matches: Match[] = [];
  let found = false;
  for (let pos = 0; pos <= chars.length; ) {
    const match = matcher.find(pos);
    if (!match) break;
    found = true;
    if (match.end > match.start) matches.push(match);
    pos = Math.max(match.end, match.start + 1);
  }
  return { matches, found };
}

/** For sed on Linux, these stand for control characters, also in brackets. For grep and Bash, they're ordinary letters. */
const CONTROL: Record<string, string> = { t: "\t", n: "\n", r: "\r", f: "\f", v: "\v", a: "\x07" };
const forSed = (source: string) => source.replace(/\\([\s\S])/g, (m, c: string) => CONTROL[c] ?? m);

/** The line after `sed 's/PATTERN/REPLACEMENT/g'`. */
export function replaceLine(regex: Regex, line: string, replacement: string, ignoreCase = false, until = Infinity): string {
  const chars = [...line];
  const matcher = new Matcher(parseRegex(forSed(regex.source), regex.flavour), chars, ignoreCase, until);
  let out = "";
  let pos = 0;
  let last = -1; // the end of the last match: an empty one right behind it doesn't count
  while (pos <= chars.length) {
    const match = matcher.find(pos);
    if (!match) break;
    out += chars.slice(pos, match.start).join("");
    if (match.end > match.start || match.start !== last) out += fill(replacement, match.groups);
    last = match.end;
    if (match.end > match.start) pos = match.end;
    else {
      out += chars[match.start] ?? "";
      pos = match.start + 1;
    }
  }
  return out + chars.slice(pos).join("");
}

/** The replacement of sed: & and \0 to \9, \n, and GNU's \U, \L, \u, \l and \E for capitals. */
function fill(replacement: string, groups: Array<string | undefined>): string {
  let out = "";
  let all: "U" | "L" | "" = "";
  let one: "u" | "l" | "" = "";
  const add = (text: string) => {
    if (text === "") return;
    let [head, rest] = [[...text][0], [...text].slice(1).join("")];
    if (all) [head, rest] = [head, rest].map(all === "U" ? toUpper : toLower);
    if (one) head = one === "u" ? toUpper(head) : toLower(head);
    one = "";
    out += head + rest;
  };
  for (const m of replacement.matchAll(/\\([\s\S])|&|[^\\&]+|\\/g)) {
    if (m[0] === "&") add(groups[0] ?? "");
    else if (m[1] === undefined) add(m[0]);
    else if (/[0-9]/.test(m[1])) add(groups[Number(m[1])] ?? "");
    else if (m[1] === "U" || m[1] === "L") [all, one] = [m[1], ""];
    else if (m[1] === "E") [all, one] = ["", ""];
    else if (m[1] === "u" || m[1] === "l") one = m[1];
    else add(CONTROL[m[1]] ?? m[1]);
  }
  return out;
}

/** Something wrong with the replacement, or nothing. */
export function replacementProblem(regex: Regex, replacement: string): string | undefined {
  for (const m of replacement.matchAll(/\\([\s\S])/g)) {
    if (/[1-9]/.test(m[1]) && Number(m[1]) > regex.groups) return `\\${m[1]} stands for the parentheses number ${m[1]} in the pattern, but there ${regex.groups === 0 ? "are none" : regex.groups === 1 ? "is only one pair" : `are only ${regex.groups} pairs`}.`;
  }
  return /(^|[^\\])(\\\\)*\\$/.test(replacement) ? "A backslash at the end has nothing to act on. For a real one, write \\\\." : undefined;
}

// ------------------------------------------------------------- explanation

export interface Part {
  text: string;
  meaning: string;
  /** How deep in parentheses. */
  depth: number;
}

const NAMES: Record<string, string> = { " ": "a space", "\t": "a tab", ".": "a dot", ",": "a comma" };
const quoted = (text: string) => `“${text}”`;
const charName = (c: string) => NAMES[c] ?? quoted(c);
const list = (words: string[]) => (words.length < 2 ? words.join("") : `${words.slice(0, -1).join(", ")} or ${words.at(-1)}`);

function describeSet(node: Node & { type: "set" }): string {
  if (node.items === WORD) return node.negated ? "any character except letters, digits and _" : "a letter, a digit or _";
  const singles = node.items.flatMap((i) => ("chars" in i ? [i.chars] : []));
  const words = node.items.flatMap((i) => {
    if ("named" in i) return [CLASSES[i.named].words];
    if ("chars" in i) return [];
    const [a, b] = i.range;
    const what = /[0-9]/.test(a) && /[0-9]/.test(b) ? "a digit" : /[a-z]/.test(a) && /[a-z]/.test(b) ? "a small letter" : /[A-Z]/.test(a) && /[A-Z]/.test(b) ? "a capital" : "a character";
    return [`${what} from ${a} to ${b}`];
  });
  const chars = [...new Set(singles)];
  if (!node.negated && words.length === 0 && chars.length > 1 && !chars.some((c) => /[\s,]/.test(c))) return `one of these characters: ${chars.join(" ")}`;
  const all = list([...words, ...chars.map(charName)]);
  return node.negated ? `one character that is not ${all}` : all;
}

function howOften({ min, max }: { min: number; max: number }): string {
  if (max === Infinity) return min === 0 ? "any number of times, also never" : min === 1 ? "once or more" : `at least ${min} times`;
  if (min === 0 && max === 1) return "once or not at all";
  if (min === max) return min === 1 ? "exactly once" : `exactly ${min} times`;
  return min === 0 ? `at most ${max} times` : `${min} to ${max} times`;
}

const ANCHORS: Record<AnchorKind, string> = {
  start: "The beginning of the line",
  end: "The end of the line",
  edge: "The edge of a word: its beginning or its end",
  "no-edge": "Not the edge of a word",
  "word-start": "The beginning of a word",
  "word-end": "The end of a word",
};

const sentence = (text: string) => text[0].toUpperCase() + text.slice(1);

/** Every part of the pattern in words, in the order in which it's written. */
export function describeRegex(regex: Regex): Part[] {
  const source = [...regex.source];
  const textOf = (n: Span) => source.slice(n.from, n.to).join("");
  const parts: Part[] = [];

  const visit = (node: Node, depth: number, often = "", text = textOf(node)): void => {
    const add = (meaning: string) => void parts.push({ text, meaning: sentence(meaning) + (often ? `, ${often}` : ""), depth });
    switch (node.type) {
      case "char":
        return add(node.char === "." ? "a real dot" : NAMES[node.char] ?? `the character ${charName(node.char)}`);
      case "any":
        return add("any character");
      case "set":
        return add(describeSet(node));
      case "anchor":
        return add(ANCHORS[node.kind]);
      case "backref":
        return add(`the same text again that parentheses number ${node.index} matched`);
      case "repeat": {
        if (node.node.type === "any" && node.max === Infinity && !often && node.min < 2) {
          return void parts.push({ text, meaning: node.min === 0 ? "Any text, also none" : "Any text, at least one character", depth });
        }
        // Several repeat signs in a row, such as (ab)?*: one after the other.
        return visit(node.node, depth, often ? `${howOften(node)}; all of that ${often}` : howOften(node), text);
      }
      case "group": {
        add(`parentheses number ${node.index}${often ? "" : ": they hold the parts below together"}`);
        const from = parts.length;
        visit(node.node, depth + 1);
        // One plain text in parentheses doesn't need a line of its own.
        if (parts.length === from + 1 && node.node.type !== "alt") {
          const [inner] = parts.splice(from, 1);
          parts[from - 1].meaning = `${inner.meaning}, in parentheses number ${node.index}${often ? `; all of that ${often}` : ""}`;
        }
        return;
      }
      case "alt": {
        parts.push({ text, meaning: "One of these:", depth });
        for (const n of node.nodes) {
          if (textOf(n) === "") parts.push({ text: "", meaning: "Nothing at all", depth: depth + 1 });
          else visit(n, depth + 1);
        }
        return;
      }
      case "concat": {
        let run: Node[] = [];
        const flush = () => {
          if (run.length === 1) visit(run[0], depth);
          else if (run.length > 1) {
            const chars = run.map((n) => (n as Node & { type: "char" }).char).join("");
            parts.push({ text: source.slice(run[0].from, run.at(-1)!.to).join(""), meaning: `The text ${quoted(chars)}`, depth });
          }
          run = [];
        };
        for (const n of node.nodes) {
          if (n.type === "char") run.push(n);
          else {
            flush();
            visit(n, depth);
          }
        }
        flush();
      }
    }
  };
  visit(regex.node, 0);
  return parts;
}

// ---------------------------------------------------------------- warnings

/** Mistakes that people make with these patterns, most of them from other programs or from wildcards. */
export function regexWarnings(regex: Regex): string[] {
  const { source, flavour, strayEscapes } = regex;
  const ext = flavour === "extended";
  const out: string[] = [];
  /** Without what stands in brackets, where every sign is an ordinary one, and without escaped signs. */
  const bare = source.replace(/\\[\s\S]/g, "\\\u0000").replace(/\[\^?\]?(?:\[:[^\]]*:\]|[^\]])*\]/g, (m) => "[" + "\u0000".repeat(Math.max(0, m.length - 2)) + "]");

  if (/^\*?\.\w+$|^\*\S*\*$|^\w+\*?\*\.\w+$/.test(source) && source.includes("*")) {
    const name = source.replace(/\./g, "\\.").replace(/^\*/, "").replace(/\*$/, "").replace(/\*/g, ".*");
    out.push(`This looks like a wildcard for file names. In a regular expression, any text is .* and a real dot is \\. so this would be ${name}${source.endsWith("*") ? "" : "$"}`);
  }
  if (ext && /[*+?}]\?/.test(bare)) out.push("In Perl, Python and JavaScript, a ? after *, + or ? means \"as little as possible\". Here it doesn't: the longest match always wins. Instead of \".*?\", write what may be inside, such as \"[^\"]*\".");
  if (!ext) {
    const signs = [
      ...(/[^*]\+/.test(bare) ? ["+"] : []), ...(/[^\s*]\?/.test(bare) ? ["?"] : []), ...(bare.includes("|") ? ["|"] : []),
      ...(/\(.*\)/.test(bare) ? ["( )"] : []), ...(/\{\d*,?\d*\}/.test(bare) ? ["{ }"] : []),
    ];
    if (signs.length > 0) out.push(`Without -E, ${list(signs).replace(" or ", " and ")} ${signs.length === 1 && signs[0].length === 1 ? "is an ordinary character" : "are ordinary characters"}. Choose grep -E above, or write a backslash in front.`);
  }
  for (const letter of new Set(strayEscapes)) {
    const instead = { d: "[0-9]", D: "[^0-9]", t: "[[:blank:]] for a space or tab", r: "$'\\r' in the shell, outside of the other quotes", n: "", h: "[[:blank:]]", A: "^", z: "$", Z: "$" }[letter];
    if (letter === "n") out.push("\\n is an ordinary n here: grep looks at one line at a time, so there is no line break in it.");
    else out.push(`\\${letter} ${{ d: "stands for a digit only in Perl, Python and JavaScript", t: "isn't a tab for grep (it is for sed on Linux)", r: "isn't a carriage return for grep (it is for sed on Linux)", f: "has a meaning only for sed on Linux", v: "has a meaning only for sed on Linux", a: "has a meaning only for sed on Linux" }[letter] ?? "has no meaning here"}: grep takes it for an ordinary ${letter}.${instead ? ` Write ${instead}.` : ""}`);
  }
  const lists = [...source.matchAll(/(?<!\\)\[(\^?\]?(?:\[:[^\]]*:\]|[^\]])*)\]/g)];
  const sets = lists.map((m) => m[1]);
  // [^\]]: the list ends at the first ], so the second one stands behind it.
  if (lists.some((m) => /(^|[^\\])\\$/.test(m[1]) && /^[^[]*\]/.test(source.slice(m.index + m[0].length)))) out.push("In brackets, a backslash is an ordinary character, so the ] behind it ends the list. To have a ] in it, put it first: []abc] or [^]abc].");
  if (sets.some((s) => /\\[a-zA-Z.\]\-]/.test(s))) out.push("In brackets, a backslash is an ordinary character: [\\d] is a backslash or a d. Write [0-9], and put ] first and - last.");
  if (sets.some((s) => /A-z/.test(s))) out.push("A-z also contains the characters [ \\ ] ^ _ and ` that stand between Z and a. Some systems refuse it. Write A-Za-z.");
  if (sets.some((s) => /^\^?\w(-\w)?(, ?\w(-\w)?)+$/.test(s))) out.push("In brackets, a comma is one of the characters, not a separator. Write [abc], [a-zA-Z].");
  if (sets.some((s) => /\w\|\w/.test(s))) out.push(`In brackets, | is one of the characters. For "this or that", write ${ext ? "(this|that)" : "this\\|that"}.`);
  // As in example.com or 5.0; a single letter on one side, as in c.t, looks intended.
  if (/([A-Za-z_]{2}|[0-9])\.([A-Za-z_]{2}|[0-9])/.test(bare)) out.push("A dot stands for any character. If you mean a real dot, write \\.");
  return out;
}

/** The pattern in single quotes, for the command line. */
export const shellQuote = (text: string): string => `'${text.replaceAll("'", `'\\''`)}'`;

/** The / of sed's s/…/…/ inside the pattern or the replacement. */
const sedPart = (text: string): string => text.replace(/\\[\s\S]|\//g, (m) => (m === "/" ? "\\/" : m));

/** s/PATTERN/REPLACEMENT/, or with another sign than / if one stands in brackets: in [^/], a backslash would be one more character. */
export function sedCommand(pattern: string, replacement: string, flags = ""): string {
  const inBrackets = [...pattern.matchAll(/\\[\s\S]|\[\^?\]?(?:\[:[^\]]*:\]|[^\]])*\]/g)].some(([m]) => m.startsWith("[") && m.includes("/"));
  const sign = inBrackets ? [..."|#,@"].find((c) => !pattern.includes(c) && !replacement.includes(c)) : undefined;
  return sign ? `s${sign}${pattern}${sign}${replacement}${sign}${flags}` : `s/${sedPart(pattern)}/${sedPart(replacement)}/${flags}`;
}
