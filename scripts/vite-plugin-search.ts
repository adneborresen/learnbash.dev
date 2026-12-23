// Vite plugin: `import entries from "virtual:search-index"`, every page of the
// site with the words to find it by. Loaded when someone opens the search.
import type { Plugin } from "vite";
import type { SearchEntry, SearchKind } from "../src/site/search-rank.ts";
import {
  challengeUrl, CHMOD_URL, CRON_URL, EXPLAIN_URL, GUIDES_URL, HOME_URL, HOWTO_URL, LICENSES_URL, PLAYGROUND_URL, PRACTICE_URL, practiceUrl, PRIVACY_URL, PROGRESS_URL, PROMPT_URL, QUIZ_URL, REFERENCE_URL, REGEX_URL, START_URL,
  type DocKind,
} from "../src/site/routes.ts";
import { PARTS } from "../src/content/parts.ts";
import { OTHER_COMMANDS, SEE } from "../src/site/explain-commands.ts";
import { SMALL_COMMANDS } from "../src/site/explain.ts";
import { loadAllExercises } from "./lib/challenges.ts";
import { loadDocs, type LoadedDoc } from "./lib/docs.ts";
import { headingId } from "./lib/markdown.ts";

const GLOSSARY_URL = "/guides/glossary/";
const ID = "virtual:search-index";
const KIND: Record<DocKind, SearchKind> = { commands: "Command", syntax: "Bash syntax", errors: "Error message", guides: "Guide", howto: "How do I …?" };
const plain = (s: string) => s.replace(/`/g, "");

/** Headings that say nothing about the page they are on. */
const EVERYWHERE = /^(usual mistakes|what it means|in (a )?scripts?|on a mac|look first|a complete example|when it doesn't work|if it doesn't do what you expect|in short|did it work\?|which one\?|recipes|on other systems|worth knowing|text|see also|questions)$/i;

/** What a page has inside: its headings, its mistakes, and the messages in its tables. */
function insideOf(body: string): string {
  const text = body.replace(/^ *(```+)[^]*?^ *\1$/gm, "");
  const found = [...text.matchAll(/^(?:#{2,3} (.+)|\s*- \*\*(.+?)\*\*|\| (`[^`|]+`)[^|]*\|)/gm)].flatMap(([, heading, mistake, cell]) => {
    // Only the way to the page about it.
    if (/^\[[^\]]*\]\(\/errors\//.test(heading ?? mistake ?? cell)) return [];
    const words = plain((heading ?? mistake ?? cell).replace(/\[([^\]]*)\]\([^)]*\)/g, "$1")).replace(/[.:]$/, "").trim();
    // From a table only what could be a message.
    return EVERYWHERE.test(words) || (cell && !/[a-z]{2,} \S.* \S/i.test(words)) ? [] : [words];
  });
  return [...new Set(found)].join(" · ");
}

/** The words of the glossary: the search shows what they mean. */
function glossaryEntries(docs: LoadedDoc[]): SearchEntry[] {
  const doc = docs.find((d) => d.url === GLOSSARY_URL);
  return [...(doc?.body ?? "").matchAll(/^- \*\*([^*]+)\*\*: (.+(?:\n  .+)*)/gm)].map(([, word, text]) => {
    const meaning = plain(text.replace(/\s+/g, " ").replace(/\[([^\]]*)\]\([^)]*\)/g, "$1").replace(/`[^`]*`|\*/g, (m) => (m === "*" ? "" : m)).replace(/ See [^.]*\.$/, ""));
    const other = [...text.matchAll(/\*([^*]+)\*/g)].map((m) => m[1]); // synonyms are in italics
    const section = headingId(doc!.body.slice(0, doc!.body.indexOf(`- **${word}**`)).match(/^## (.+)$/gm)!.at(-1)!);
    return { title: word, url: `${GLOSSARY_URL}#${section}`, kind: "Word", text: meaning, words: `meaning · ${other.join(" · ")}` };
  });
}

/** The commands without a page of their own, with the line that explains them on /explain/. */
function otherCommands(docs: LoadedDoc[]): SearchEntry[] {
  const known = new Set(docs.flatMap((d) => [d.slug, ...d.slug.split("-"), ...d.meta.keywords]));
  const small = Object.entries(SMALL_COMMANDS).filter(([name]) => !known.has(name));
  return [...Object.entries(OTHER_COMMANDS), ...small].map(([name, text]) => ({ title: name, url: Object.hasOwn(SEE, name) ? SEE[name] : `${EXPLAIN_URL}#${encodeURIComponent(name)}`, kind: "Other command", text, words: "" }));
}

export function searchEntries(): SearchEntry[] {
  const { challenges, practice } = loadAllExercises();
  const { docs } = loadDocs();
  const page = (title: string, url: string, text: string, words = ""): SearchEntry => ({ title, url, kind: "Page", text, words });
  return [
    ...docs.map(
      (d): SearchEntry => ({
        title: plain(d.meta.title),
        url: d.url,
        kind: KIND[d.kind],
        text: plain(d.meta.description),
        // Separated, so that a phrase can't be found across two keywords.
        words: [d.slug, ...d.meta.keywords].join(" · "),
        inside: d.url === GLOSSARY_URL ? undefined : insideOf(d.body) || undefined,
        options: d.meta.options.length > 0 ? d.meta.options.flatMap((o) => o.flags).join(" ") : undefined,
      }),
    ),
    ...glossaryEntries(docs),
    ...otherCommands(docs),
    ...challenges.map((c): SearchEntry => {
      const part = PARTS.findIndex((p) => p.id === c.meta.module);
      return {
        title: c.meta.title,
        url: challengeUrl(c.meta.id),
        kind: "Course",
        text: `${c.meta.concept} · Part ${part + 1}: ${PARTS[part].title}`,
        words: c.meta.introduces.join(" "),
      };
    }),
    ...practice.map(
      (p): SearchEntry => ({
        title: p.meta.title,
        url: practiceUrl(p.meta.id),
        kind: "Practice",
        text: `${p.meta.level} · ${p.meta.topics.join(", ")}`,
        words: `${p.meta.topics.join(" ")} ${p.meta.id.replaceAll("-", " ")}`,
      }),
    ),
    page("The course", HOME_URL, "All parts, from the first command to complete tools", "start beginner lessons tutorial · bash challenges · bash tutorial · linux tutorial · learn bash · learn linux · learn linux command line free · learn shell scripting · training"),
    page("Where should I start?", START_URL, "Up to 16 questions that find the right part of the course for you", "level test placement assessment beginner advanced skills"),
    page("Practice", PRACTICE_URL, "Drills, scripts to write and broken machines to fix", "exercises · bash challenges · bash exercises · codewars bash · exercism bash · kata · bash practice problems"),
    page("Playground", PLAYGROUND_URL, "An empty Linux machine with an editor, to try anything", "terminal sandbox editor share script · online bash · online shell · online terminal · online linux · linux terminal online · run bash online · online bash compiler · bash compiler · try bash · shellcheck online · bash syntax checker · bash validator · check my script · bash linter"),
    page("Reference", REFERENCE_URL, "Commands, Bash syntax and error messages with examples you can run", "cheat sheet commands list"),
    page("Guides", GUIDES_URL, "How the shell works, explained step by step", "articles tutorials"),
    page("How do I …?", HOWTO_URL, "Short answers to everyday questions, each with an example that was run", "howto recipes questions answers faq snippets"),
    page("Explain a command", EXPLAIN_URL, "Paste a command line and see what each part does", "explainshell · what does this command do · is this command safe"),
    page("chmod calculator", CHMOD_URL, "Permissions as a number, as letters and in words: 755, 644, rwxr-xr-x", "chmod 755 · chmod 644 · chmod 777 · permissions calculator · file permissions · octal"),
    page("When does this cron job run?", CRON_URL, "Paste a crontab line and see when it runs, and what is wrong with it", "cron calculator · crontab guru · cron expression · crontab schedule · cron every 5 minutes · cron generator · cron to systemd timer · oncalendar · quartz cron · spring cron"),
    page("Regular expression tester", REGEX_URL, "Try a pattern as grep, sed and Bash read it: what it finds, and what each part means", "regex tester · regex online · regex101 · regexp · grep pattern test · sed replace test · posix regex · extended regular expression"),
    page("Prompt builder", PROMPT_URL, "Choose what the prompt shows and in which colours; get the lines for Bash or zsh", "PS1 generator · bash prompt generator · zsh prompt · customise the terminal · change prompt colour · git branch in the prompt · bashrc"),
    page("Quiz", QUIZ_URL, "What does Bash print? Short questions that come back until they stick", "test questions"),
    page("Your progress", PROGRESS_URL, "What you've solved; move it to another browser; save the site for offline use; certificates", "export import backup certificate · work offline · save for offline use · delete my progress · reset progress · start over"),
    page("Privacy", PRIVACY_URL, "No accounts, no cookies, no ads: what is counted, and what stays in your browser", "cookies · tracking · personal data · gdpr · privacy policy · delete my data"),
    page("Licenses & source code", LICENSES_URL, "The free software that this site is made of", "license · licence · open source · source code · copyright"),
  ];
}

export function searchPlugin(): Plugin {
  return {
    name: "learnbash-search",
    resolveId: (id) => (id === ID ? "\0" + ID : undefined),
    load: (id) => (id === "\0" + ID ? `export default ${JSON.stringify(searchEntries())};` : undefined),
  };
}
