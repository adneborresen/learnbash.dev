// Pages that explain what Bash says when it can't read a script.
const PAGES: Array<[RegExp, string]> = [
  [/unexpected end of file|here-document at line \d+ delimited by/, "/errors/unexpected-end-of-file/"],
  [/unexpected EOF while looking for matching/, "/errors/unexpected-eof-matching/"],
  [/conditional binary operator|conditional expression/, "/errors/conditional-binary-operator/"],
  [/unexpected token/, "/errors/unexpected-token/"],
  [/not a valid identifier/, "/errors/not-a-valid-identifier/"],
];

/** The page about a message of Bash, e.g. "line 4: syntax error near unexpected token `done'". */
export const syntaxErrorPage = (message: string): string | undefined => PAGES.find(([pattern]) => pattern.test(message))?.[1];
