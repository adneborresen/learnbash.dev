// URLs of the site's pages. Shared by the pages, the Vite plugins (which
// write one HTML file per exercise and document) and the tests.

/** The one public address (the site is also reachable at learnbash.pages.dev). */
export const SITE_ORIGIN = "https://learnbash.dev";

export const HOME_URL = "/";
export const PRACTICE_URL = "/practice/";
export const PLAYGROUND_URL = "/playground/";
export const REFERENCE_URL = "/reference/";
export const GUIDES_URL = "/guides/";
export const HOWTO_URL = "/howto/";
export const EXPLAIN_URL = "/explain/";
export const SYMBOLS_URL = "/guides/symbols/";
export const CHMOD_URL = "/chmod/";
export const CRON_URL = "/cron/";
export const REGEX_URL = "/regex/";
export const PROMPT_URL = "/prompt/";
export const QUIZ_URL = "/quiz/";
export const START_URL = "/start/";
export const PROGRESS_URL = "/progress/";
export const LICENSES_URL = "/licenses/";
export const PRIVACY_URL = "/privacy/";

/** The tester for regular expressions, with a pattern in it. */
export function regexUrl(state: { re: string; basic?: boolean; ignoreCase?: boolean; replacement?: string; text?: string }): string {
  const params = new URLSearchParams({ re: state.re });
  if (state.basic) params.set("basic", "1");
  if (state.ignoreCase) params.set("i", "1");
  if (state.replacement) params.set("with", state.replacement);
  if (state.text !== undefined) params.set("text", state.text);
  return `${REGEX_URL}#${params}`;
}

export function challengeUrl(id: string): string {
  return `/challenges/${id}/`;
}

export function practiceUrl(id: string): string {
  return `/practice/${id}/`;
}

const SLUG = "[a-z0-9]+(?:-[a-z0-9]+)*";
const CHALLENGE = new RegExp(`^/challenges/(${SLUG})/?$`);
const PRACTICE = new RegExp(`^/practice/(${SLUG})/?$`);

/** The challenge id in a challenge page's path, e.g. "/challenges/look-around/". */
export function challengeIdFromPath(pathname: string): string | undefined {
  return CHALLENGE.exec(pathname)?.[1];
}

/** The exercise id in a practice page's path, e.g. "/practice/count-words/". */
export function practiceIdFromPath(pathname: string): string | undefined {
  return PRACTICE.exec(pathname)?.[1];
}

/** The kinds of documents: folders in content/ and the first part of their URL. */
export const DOC_KINDS = ["commands", "syntax", "errors", "guides", "howto"] as const;
export type DocKind = (typeof DOC_KINDS)[number];

export function docUrl(kind: DocKind, slug: string): string {
  return `/${kind}/${slug}/`;
}

const DOC = new RegExp(`^/(${DOC_KINDS.join("|")})/(${SLUG})/?$`);

export function docFromPath(pathname: string): { kind: DocKind; slug: string } | undefined {
  const m = DOC.exec(pathname);
  return m ? { kind: m[1] as DocKind, slug: m[2] } : undefined;
}
