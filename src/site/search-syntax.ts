// What a pasted piece of Bash is about: "${name:-x}", "{1..10}" and "* * * * *"
// have no words that a search could find.

/** The first pattern that fits decides. */
const PIECES: Array<[RegExp, string]> = [
  [/^:\s*\(\s*\)\s*\{\s*:\s*\|\s*:\s*&\s*\}/, "/errors/cannot-fork/"],
  [/^#!/, "/syntax/shebang/"],
  [/^(\/usr)?\/bin\/(ba)?sh$/, "/syntax/shebang/"],
  // Arithmetic and other brackets
  [/^(\w+=)?\$?\(\(/, "/syntax/arithmetic/"],
  [/^(\w+=)?"?\$\(/, "/syntax/command-substitution/"],
  [/^[<>]\(/, "/syntax/process-substitution/"],
  [/^"?\$\{!?#?\w+\[|^\w+\+?=\(|^\w+\[\w+\]=/, "/syntax/arrays/"],
  [/^"?\$\{\w+:?[-=?+]/, "/syntax/default-values/"],
  [/^"?\$\{(#\w+\}|\w+([#%/^,@]|:\s*-?[\d$]))/, "/syntax/string-operations/"],
  [/^"?\$\{\w+\}"?$/, "/syntax/parameter-expansion/"],
  [/^\{[\w-]+\.\.[\w-]+(\.\.\d+)?\}$|^\{[\w.-]*(,[\w.-]*)+\}$/, "/syntax/brace-expansion/"],
  // Redirections
  [/^<<<\s*\S/, "/syntax/here-string/"],
  [/^<<-?\s*['"\\]?\w/, "/syntax/here-document/"],
  [/^(\d|&)?>>?\s*\/dev\/null(\s+2>&1)?$/, "/syntax/dev-null/"],
  [/^\d?>&\d$/, "/syntax/redirect-errors/"],
  // Conditions and loops
  [/^\[\[?\s+(!\s+)?-[defLrswx]\s/, "/syntax/file-tests/"],
  [/^\[\[?\s.*\s-(eq|ne|lt|le|gt|ge)\s|^-(eq|ne|lt|le|gt|ge)\b/, "/syntax/compare-numbers/"],
  [/^\[\[\s.*\s=~\s/, "/syntax/regex-match/"],
  [/^\[\[?\s+(-[nz]\s|.*\s(==?|!=)\s)/, "/syntax/compare-strings/"],
  [/^\[\[?\s+\S/, "/syntax/test/"],
  [/^(function\s+)?[\w-]+\s*\(\)\s*(\{.*)?$/, "/syntax/functions/"],
  // Names of files, permissions, schedules, colours
  [/^[-dlbcps][r-][w-][xsS-][r-][w-][xsS-][r-][w-][xtT-][.+@]?$/, "/guides/permissions/"],
  [/^(\*|\d[\d,-]*)(\/\d+)?(\s+(\*|[\da-z][\da-z,-]*)(\/\d+)?){4}(\s|$)/i, "/cron/"],
  [/^@(reboot|hourly|daily|weekly|monthly|yearly)$/, "/cron/"],
  [/\\(033|e|x1b)\[/i, "/howto/print-in-colour/"],
  [/^[\w./~-]*\*[\w.*?~-]*$/, "/syntax/glob/"],
  [/^\[\^?\w-\w[\w-]*\]$/, "/guides/wildcards-and-regular-expressions/"],
];

/** The address of the page about this piece of Bash, if it's nothing but that. */
export function syntaxOf(query: string): string | undefined {
  const line = query.trim();
  // A sign alone has several meanings, and "* " could be anything.
  if (line.length < 3 || /^[\w ]+$/.test(line)) return undefined;
  return PIECES.find(([piece]) => piece.test(line))?.[1];
}
