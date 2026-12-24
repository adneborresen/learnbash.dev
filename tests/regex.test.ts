import { spawnSync } from "node:child_process";
import { describe, expect, test } from "vitest";
import {
  describeRegex, matchLine, parseRegex, RegexError, regexWarnings, replaceLine, replacementProblem, sedCommand, shellQuote, type Flavour,
} from "../src/site/regex.ts";
import { explainCommand, type CommandData } from "../src/site/explain.ts";

const found = (re: string, line: string, flavour: Flavour = "extended", ignoreCase = false) =>
  matchLine(parseRegex(re, flavour), line, ignoreCase).matches.map((m) => m.groups[0]);
const problem = (re: string, flavour: Flavour = "extended") => {
  try {
    parseRegex(re, flavour);
    return "";
  } catch (error) {
    if (error instanceof RegexError) return error.message;
    throw error;
  }
};

describe("regular expressions", () => {
  test.each<[re: string, line: string, found: string[], flavour?: Flavour]>([
    ["[0-9]+", "3 of 15", ["3", "15"]],
    ["[0-9]{4}-[0-9]{2}", "on 2026-03-14", ["2026-03"]],
    ["colou?r", "color colour", ["color", "colour"]],
    // Of several possibilities, the longest wins, not the first.
    ["cat|cats|category", "a category", ["category"]],
    ['"[^"]*"', 'say "a" and "b"', ['"a"', '"b"']],
    ['".*"', 'say "a" and "b"', ['"a" and "b"']],
    ["\\<cat\\>", "cat scat cats cat", ["cat", "cat"]],
    ["\\bcat", "cat scat cats", ["cat", "cat"]],
    ["([a-z]+) \\1", "the the end", ["the the"]],
    ["(.)(.)\\2\\1", "an abba song", ["abba"]],
    ["[]x]+", "a]x]", ["]x]"]],
    ["[^]]+", "a]b", ["a", "b"]],
    ["[\\d]", "a\\d1", ["\\", "d"]],
    ["[[:upper:]][[:lower:]]+", "Ada and Élise", ["Ada", "Élise"]],
    ["a.c", "a😀c abc", ["a😀c", "abc"]],
    ["a+(b)", "a+(b) aab", ["a+(b)"], "basic"],
    ["a\\+\\(b\\)", "a+(b) aab", ["aab"], "basic"],
    ["*a", "*a a", ["*a"], "basic"],
    ["x\\{2\\}", "x xx xxx", ["xx", "xx"], "basic"],
    ["\\(ab\\)*c\\|d", "ababc d", ["ababc", "d"], "basic"],
    ["1^2$3", "1^2$3", ["1^2$3"], "basic"],
    // The accent as a character of its own, a Roman numeral, a wide space: compared with grep on Linux.
    ["[[:alpha:]]+", "Ⅷ 5a", ["Ⅷ", "a"]],
    ["[[:space:]]", "a\u2003b\u00a0c", ["\u2003"]],
  ])("%s in %j", (re, line, expected, flavour) => {
    expect(found(re, line, flavour)).toEqual(expected);
  });

  test("a line can match without any text to mark", () => {
    for (const re of ["^", "$", "x*", "^$|b"]) expect(matchLine(parseRegex(re, "extended"), ""), re).toEqual({ matches: [], found: true });
    expect(matchLine(parseRegex("^$", "extended"), "a").found).toBe(false);
  });

  test("ignoring capitals", () => {
    expect(found("the", "The THE the", "extended", true)).toEqual(["The", "THE", "the"]);
    expect(found("[a-c]+\\>", "ABC xb", "extended", true)).toEqual(["ABC", "b"]);
    expect(found("\\<([a-z]+) \\1", "The the", "extended", true)).toEqual(["The the"]);
    expect(found("ss", "Straße STRASSE", "extended", true)).toEqual(["SS"]);
  });

  test("what the parentheses hold", () => {
    const groups = (re: string, line: string) => matchLine(parseRegex(re, "extended"), line).matches.map((m) => m.groups.slice(1));
    expect(groups("([a-z]+)=([0-9]*)", "a=1 bc=")).toEqual([["a", "1"], ["bc", ""]]);
    expect(groups("(a|(b))+", "ab")).toEqual([["b", "b"]]);
    expect(groups("(x)?y", "y")).toEqual([[undefined]]);
    expect(groups("(.*)-(.*)", "a-b-c")).toEqual([["a-b", "c"]]);
    expect(groups("([a-z]*){1,2}", "ab")).toEqual([["ab"]]);
  });

  test("what sed makes of it", () => {
    const sed = (re: string, replacement: string, line: string) => replaceLine(parseRegex(re, "extended"), line, replacement);
    expect(sed("([0-9]+)/([0-9]+)/([0-9]+)", "\\3-\\2-\\1", "on 04/05/2026.")).toBe("on 2026-05-04.");
    expect(sed("[0-9]+", "#&", "7 and 11")).toBe("#7 and #11");
    expect(sed("\\<[a-z]", "\\u&", "ada lovelace")).toBe("Ada Lovelace");
    expect(sed("(a)(b)", "\\U\\1\\E\\2 \\& \\\\", "ab")).toBe("Ab & \\");
    expect(sed("b*", "x", "abc")).toBe("xaxcx");
    // sed on Linux knows \t, also in brackets. grep doesn't.
    expect(sed("\\t", ";", "a\tbt")).toBe("a;bt");
    expect(sed("[\\t ]+", "\\t", "a \t b")).toBe("a\tb");
    expect(found("\\t", "a\tbt")).toEqual(["t"]);
    expect(sed(".*", "\\U&", "Straße")).toBe("STRAßE");
    expect(replacementProblem(parseRegex("(a)", "extended"), "\\2")).toMatch(/only one pair/);
    expect(replacementProblem(parseRegex("(a)", "extended"), "\\1 \\\\2")).toBeUndefined();
  });

  test.each<[re: string, message: RegExp, flavour?: Flavour]>([
    ["(a", /never closed/], ["a)", /no opening/], ["[abc", /never closed/], ["*.txt", /write \.\*/], ["a{2", /After \{/], ["a{3,2}", /larger/], ["[z-a]", /backwards/],
    ["[:digit:]", /\[\[:digit:\]\]/], ["[[:numbers:]]", /no class/], ["(?:a)", /plain parentheses/], ["(?=a)", /grep -P/], ["a\\", /backslash/], ["\\1", /in front/],
    ["\\(a", /leave out the backslash/, "basic"], ["a\\{2", /never closed/, "basic"],
  ])("%s has an error", (re, message, flavour) => {
    expect(problem(re, flavour)).toMatch(message);
  });

  test("warnings about habits from other programs", () => {
    const warned = (re: string, flavour: Flavour = "extended") => regexWarnings(parseRegex(re, flavour)).join(" ");
    for (const [re, part, flavour] of [
      ["\\d+", "[0-9]"], ['".*?"', "longest match"], ["\\tx", "[[:blank:]]"], ["[a,b]", "comma"], ["[\\w.]", "In brackets, a backslash"], ["[A-z]", "A-Za-z"],
      ["[ERROR|WARN]", "(this|that)"], ["example.com", "any character"], ["*.txt", "\\.txt$", "basic"], ["report*.txt", "report.*\\.txt$"],
      ["a+", "Without -E, + is", "basic"], ["(a|b)", "| and ( ) are", "basic"],
      ["[^\\]]+", "put it first"], ["a\\r$", "$'\\r'"], ["[A-z]", "refuse"],
    ] as Array<[string, string, Flavour?]>) expect(warned(re, flavour), re).toContain(part);
    for (const [re, flavour] of [
      ["[0-9]+"], ["example\\.com"], ["^a.*b$"], ["([a-z]+)=\"([^\"]*)\""], ["[[:alnum:]._%+-]+@[[:alnum:].-]+\\.[[:alpha:]]{2,}"], ["https?://[^[:space:]\"<>]+"],
      ["a.b*", "basic"], ["\\(a\\|b\\)\\+", "basic"], ["\\w\\+ \\bx", "basic"], ["[,;]"], ["[|;]"], ["^[^|]*[|]"], ["\\<([[:alpha:]]+) \\1\\>"],
    ] as Array<[string, Flavour?]>) expect(warned(re, flavour), re).toBe("");
  });

  test("each part in words", () => {
    const parts = (re: string, flavour: Flavour = "extended") => describeRegex(parseRegex(re, flavour)).map((p) => `${"  ".repeat(p.depth)}${p.text}: ${p.meaning}`);
    expect(parts("^[0-9]{2,4} cats?$")).toEqual([
      "^: The beginning of the line", "[0-9]{2,4}: A digit from 0 to 9, 2 to 4 times", " cat: The text “ cat”", "s?: The character “s”, once or not at all", "$: The end of the line",
    ]);
    expect(parts("(ERROR|.*)\\.")).toEqual([
      "(ERROR|.*): Parentheses number 1: they hold the parts below together", "  ERROR|.*: One of these:", "    ERROR: The text “ERROR”", "    .*: Any text, also none", "\\.: A real dot",
    ]);
    expect(parts("\\([[:alpha:]_]\\+\\)\\1", "basic")).toEqual([
      "\\([[:alpha:]_]\\+\\): A letter or “_”, once or more, in parentheses number 1", "\\1: The same text again that parentheses number 1 matched",
    ]);
  });

  test("a long line doesn't take forever", () => {
    const start = performance.now();
    expect(found("(a*)*b", "a".repeat(200))).toEqual([]);
    expect(found(".*.*.*x", "ab ".repeat(100))).toEqual([]);
    expect(() => found("(.*)(.*)(.*)\\1\\2\\3x", "ab ".repeat(100))).toThrow(/too many/);
    expect(performance.now() - start).toBeLessThan(10_000);
  });

  test("a page doesn't hang: after the time is up, the search ends", () => {
    const line = "ab ".repeat(3000);
    for (const re of ["(a|b| )*(a|b| )*x", ".*.*x", "(.*)(.*)\\1\\2x"]) {
      const start = performance.now();
      expect(() => matchLine(parseRegex(re, "extended"), line, false, start + 100), re).toThrow(RegexError);
      expect(performance.now() - start, re).toBeLessThan(1500);
    }
    // The pattern of every beginner on a long line has to be quick.
    const start = performance.now();
    expect(found(".*;", line)).toEqual([]);
    expect(found("[a-z ]+$", line)).toEqual([line]);
    expect(performance.now() - start).toBeLessThan(1000);
  });

  test("the command for sed uses another sign if a / stands in brackets", () => {
    expect(sedCommand("a/b", "c/d", "g")).toBe("s/a\\/b/c\\/d/g");
    expect(sedCommand("^[^/]*/", "", "g")).toBe("s|^[^/]*/||g");
    expect(sedCommand("[^/|]*", "#", "g")).toBe("s,[^/|]*,#,g");
    expect(sedCommand("\\[/", "", "")).toBe("s/\\[\\///");
  });

  test("the explainer links to the tester", () => {
    const option = (flag: string, arg?: string) => ({ flags: [flag], arg, text: `What ${flag} does.` });
    const command = (...options: Array<ReturnType<typeof option>>) => ({ text: "", url: "/", options });
    const commandData: CommandData = {
      commands: { grep: command(option("-r"), option("-n"), option("-i"), option("-E"), option("-F"), option("-P")), sed: command(option("-E"), option("-n")), find: command() },
      pages: [],
    };
    const link = (line: string) => explainCommand(line, commandData).find((p) => p.url?.startsWith("/regex/"))?.url;
    const params = (line: string) => Object.fromEntries(new URLSearchParams(link(line)?.split("#")[1]));
    expect(params("grep -rniE '^a+b' src")).toEqual({ re: "^a+b", i: "1" });
    expect(params("ls | grep 'x.*y'")).toEqual({ re: "x.*y", basic: "1" });
    expect(params("sed -E 's/([a-z]+) x/\\1/g' a.txt")).toEqual({ re: "([a-z]+) x", with: "\\1" });
    expect(params("sed 's|/usr/[a-z]*|&/x|' a.txt")).toEqual({ re: "/usr/[a-z]*", basic: "1", with: "&/x" });
    for (const line of ["grep TODO x", "grep -F 'a.b' x", "grep -P '\\d+' x", 'grep "^$name" x', "sed -n '3p' x", "find . -name '*.log'"]) expect(link(line), line).toBeUndefined();
  });
});

// The page has its own matcher, because a browser has no grep. This compares the two with random patterns.
const gnu = ["grep", "sed"].every((command) => spawnSync(command, ["--version"], { encoding: "utf8" }).stdout?.includes("GNU"));

describe.skipIf(!gnu)("compared with GNU grep and sed", () => {
  const LINES = [
    "", "a", "ab", "abc", "aab", "aabb", "abab", "a b", "ab ab", "1-2", "a1b", "cab", "bb", "a.b", "(a)", "{2}", "a+b", "*a", "-", "aaa bbb", "abcabc", "B a", "a|b", "A.b",
  ];
  const run = (command: string, args: string[]) => {
    const { status, stdout } = spawnSync(command, args, { input: LINES.join("\n") + "\n", encoding: "utf8", env: { ...process.env, LC_ALL: "C.UTF-8" } });
    return { status, stdout };
  };

  /** The same patterns in every run (mulberry32). */
  let seed = 2026;
  const random = () => {
    seed = (seed + 0x6d2b79f5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  const pick = <T>(list: T[]): T => list[Math.floor(random() * list.length)];

  function pattern(b: string, depth: number): string {
    const sequence = () => Array.from({ length: 1 + Math.floor(random() * 3) }, piece).join("");
    const piece = (): string => {
      if (depth === 1 && random() < 0.1) return pick(["\\b", "\\<", "\\>", "^", "$"]);
      const group = depth > 0 && random() < 0.3;
      const atom = group ? `${b}(${pattern(b, depth - 1)}${b})` : pick(["a", "b", "c", "a", "b", ".", "[ab]", "[^a]", "[a-c1]", "[[:alnum:]]", "[]a.-]", "\\w", "\\.", " "]);
      return atom + (random() < 0.5 ? "" : pick(["*", `${b}+`, `${b}?`, ...(group ? [] : [`${b}{2${b}}`, `${b}{1,2${b}}`, `${b}{2,${b}}`])]));
    };
    let text = sequence();
    while (random() < 0.25) text += `${b}|${sequence()}`;
    return text;
  }
  /** Any signs in a row; many of these patterns are wrong. */
  const jumble = () => Array.from({ length: 1 + Math.floor(random() * 6) }, () => pick(["a", "b", ".", "[ab]", "[^", "]", "\\", "(", ")", "|", "*", "+", "?", "{", "{2}", "{1,", "}", "^", "$", "\\(", "\\)", "\\{", "\\}", "1", ",", "-"])).join("");

  test("150 patterns find the same and replace the same", () => {
    for (let i = 0; i < 150; i++) {
      const flavour = pick<Flavour>(["extended", "basic"]);
      const ignoreCase = random() < 0.2;
      const re = pattern(flavour === "basic" ? "\\" : "", 1);
      if (problem(re, flavour)) continue;
      const regex = parseRegex(re, flavour);
      const E = flavour === "extended" ? ["-E"] : [];
      const mine = LINES.flatMap((line, n) => matchLine(regex, line, ignoreCase).matches.map((m) => `${n + 1}:${m.groups[0]}\n`)).join("");
      expect(mine, `grep -no ${E} ${re}`).toBe(run("grep", ["-no", ...E, ...(ignoreCase ? ["-i"] : []), "-e", re]).stdout);
      const replacement = pick(["<&>", regex.groups > 0 ? "[\\1]" : "", "\\U&"]);
      const replaced = LINES.map((line) => `${replaceLine(regex, line, replacement, ignoreCase)}\n`).join("");
      expect(replaced, `sed ${E} s/${re}/${replacement}/g`).toBe(run("sed", [...E, sedCommand(re, replacement, `g${ignoreCase ? "I" : ""}`)]).stdout);
    }
  }, 60_000);

  test("150 jumbled patterns are wrong for sed when they are here", () => {
    for (let i = 0; i < 150; i++) {
      const flavour = pick<Flavour>(["extended", "basic"]);
      const re = jumble();
      const { status } = run("sed", [...(flavour === "extended" ? ["-E"] : []), `s\u0001${re}\u0001x\u0001`]);
      expect(problem(re, flavour) !== "", `sed ${flavour} ${re}`).toBe(status !== 0);
    }
  }, 60_000);

  test("quoting for the shell", () => {
    const { stdout } = spawnSync("bash", ["-c", `echo "it's" | sed ${shellQuote(sedCommand("'s", "a/b\\/c"))}`], { encoding: "utf8" });
    expect(stdout).toBe("ita/b/c\n");
  });
});
