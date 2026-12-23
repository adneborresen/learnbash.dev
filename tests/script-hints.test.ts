import { spawnSync } from "node:child_process";
import { existsSync, globSync, readFileSync } from "node:fs";
import { describe, expect, test } from "vitest";
import { PLAYGROUND_EXAMPLES, PLAYGROUND_SETUP } from "../src/content/playground.ts";
import { scriptHints } from "../src/site/script-hints.ts";
import { syntaxErrorPage } from "../src/site/syntax-errors.ts";

/** Without the marks around code, which must come in pairs. */
const plain = (text: string) => {
  expect(text).toMatch(/^[^‹›]*(‹[^‹›]+›[^‹›]*)*$/);
  return text.replace(/[‹›]/g, "");
};
/** The hints for some lines behind a first line for Bash, so that line 2 is the first one given. */
const hints = (body: string) => scriptHints(`#!/bin/bash\n${body}\n`);
const texts = (body: string) => hints(body).map((h) => `${h.lines.join(",")}: ${plain(h.text)}`);

describe("mistakes in a script", () => {
  // What is wrong, the hint, and the same thing done well, which must give no hint at all.
  test.each<[wrong: string, hint: RegExp, right: string]>([
    // quotes
    ["cp $1 /tmp/", /^2: Without quotes, \$1 is split/, 'cp "$1" /tmp/'],
    ['echo "a"\nrm ${file}.txt', /^3: Without quotes, \$\{file\} is split/, 'echo "a"\nrm "${file}.txt"'],
    ["for f in $@; do\n  echo hi\ndone", /^2: Without quotes, \$@ is split.*Write "\$@"/, 'for f in "$@"; do\n  echo hi\ndone'],
    ["rm $*", /Write "\$@"/, 'rm "$@"'],
    ['files=(a b)\nls ${files[@]}', /^3: Without quotes, \$\{files\[@\]\}/, 'files=(a b)\nls "${files[@]}"'],
    ["touch $(date +%F).log", /^2: Without quotes, the output of \$\(date \+%F\)/, 'touch "$(date +%F).log"'],
    ["echo hi > $1", /^2: Put \$1 in quotes.*ambiguous redirect/, 'echo hi > "$1"'],
    ["[ $1 = yes ] && echo ok", /^2: Without quotes, this test breaks when \$1 is empty/, '[ "$1" = yes ] && echo ok'],
    ["if [ -n $1 ]; then echo ok; fi", /^2: Without quotes, \[ -n \$1 \] is always true/, 'if [ -n "$1" ]; then echo ok; fi'],
    ["name=Ada\necho 'Hello $name'", /^3: In single quotes, \$name is printed as it is/, 'name=Ada\necho "Hello $name"'],
    ['cat "~/list.txt"', /^2: In quotes, ~ isn't your home folder. Write "\$HOME\/list.txt"/, "cat ~/list.txt"],
    ['list="~/list.txt"\nif [ -f "$list" ]; then echo ok; fi', /^2: In quotes, ~ isn't/, 'list=~/list.txt\nif [ -f "$list" ]; then echo ok; fi'],
    ["find . -name *.txt", /^2: Put the pattern in quotes: -name '\*\.txt'/, "find . -name '*.txt'"],
    ["missing=()\nmissing+=($1)", /^3: Without quotes, \$1 becomes several elements.*missing\+=\("\$1"\)/, 'missing=()\nmissing+=("$1")'],

    // variables
    ["$name=Ada", /^2: To set a variable, write its name without the \$: name=/, "name=Ada"],
    ["name = Ada", /^2: .*space/i, "name=Ada"],
    ["name= Ada", /^2: There must be no space after the =/, "name=Ada"],
    ["count=1\ncount=$count + 1", /^3: Bash doesn't calculate here.*count=\$\(\(…\)\)/, "count=1\ncount=$((count + 1))"],
    ['message=hi\necho "$mesage"', /^3: \$mesage is never set. Do you mean \$message\?/, 'message=hi\necho "$message"'],
    ['Name=hi\necho "$name"', /^3: \$name is never set. Do you mean \$Name\?/, 'name=hi\necho "$name"'],
    ["read $name", /^2: read takes the name of the variable, without the \$: read name/, "read -r name"],
    ['rooms=(red blue)\necho "$rooms"', /^3: rooms is a list, and \$rooms is only its first element/, 'rooms=(red blue)\necho "${rooms[*]}"'],
    ['codes[Peru]=51\necho "${codes[Peru]}"', /^2: .*declare -A codes/, 'declare -A codes\ncodes[Peru]=51\necho "${codes[Peru]}"'],

    // tests
    ["if [ $# > 2 ]; then echo many; fi", /^2: In \[ \], > is a redirection: this creates a file/, "if [ $# -gt 2 ]; then echo many; fi"],
    ['if [[ "$1" > 5 ]]; then echo big; fi', /^2: > compares texts here, so 10 comes before 9/, "if (( $1 > 5 )); then echo big; fi"],
    ['if [ -f "$1" && -r "$1" ]; then echo ok; fi', /^2: && doesn't work inside of \[ \]/, 'if [ -f "$1" ] && [ -r "$1" ]; then echo ok; fi'],
    ["if [ grep -q x list.txt ]; then echo ok; fi", /^2: \[ compares values, it doesn't run a command. Write if grep/, "if grep -q x list.txt; then echo ok; fi"],
    ['if [ "$1" -eq yes ]; then echo ok; fi', /^2: -eq compares numbers, and yes is a text/, 'if [ "$1" = yes ]; then echo ok; fi'],
    ['if [ "$1" = yes]; then echo ok; fi', /^2: There must be a space in front of the \]/, 'if [ "$1" = yes ]; then echo ok; fi'],
    ['if [[ $1 =~ "^[0-9]+$" ]]; then echo ok; fi', /^2: In quotes, the regular expression is taken as plain text/, "if [[ $1 =~ ^[0-9]+$ ]]; then echo ok; fi"],
    ['if [[ $1 == "*.txt" ]]; then echo ok; fi', /^2: In quotes, \* and \? are ordinary/, "if [[ $1 == *.txt ]]; then echo ok; fi"],
    ['if [ "$1" != a ] || [ "$1" != b ]; then exit 1; fi', /^2: This is always true/, 'if [ "$1" != a ] && [ "$1" != b ]; then exit 1; fi'],
    ["grep -q x list.txt\nif [ $? -eq 0 ]; then echo ok; fi", /^3: You can put the command itself behind if/, "if grep -q x list.txt; then echo ok; fi"],
    ['if [ "$1" = a ]; then\n  echo A\nelse if [ "$1" = b ]; then\n  echo B\nfi', /^4: else if begins a new if/, 'if [ "$1" = a ]; then\n  echo A\nelif [ "$1" = b ]; then\n  echo B\nfi'],

    // loops
    ["for f in $(ls); do\n  echo hi\ndone", /^2: The names are split at spaces/, "for f in *; do\n  echo hi\ndone"],
    ['n=3\nfor i in {1..$n}; do\n  echo "$i"\ndone', /^3: Braces such as \{1\.\.\$n\}/, 'n=3\nfor ((i = 1; i <= n; i++)); do\n  echo "$i"\ndone'],
    ['for f in "*.txt"; do\n  echo "$f"\ndone', /^2: In quotes, the star isn't replaced/, 'for f in *.txt; do\n  echo "$f"\ndone'],
    ['words="a b"\nfor w in "$words"; do\n  echo "$w"\ndone', /^3: In quotes, "\$words" is one single value/, 'words=(a b)\nfor w in "${words[@]}"; do\n  echo "$w"\ndone'],
    ['while read line; do\n  echo "$line"\ndone < list.txt', /^2: Without -r, read takes a backslash/, 'while IFS= read -r line; do\n  echo "$line"\ndone < list.txt'],
    [
      'n=0\ncat list.txt | while IFS= read -r line; do\n  n=$((n + 1))\ndone\necho "$n"',
      /^3: After a \|, the loop runs in a process of its own: what it does to n is lost/,
      'n=0\nwhile IFS= read -r line; do\n  n=$((n + 1))\ndone < list.txt\necho "$n"',
    ],
    ['while IFS= read -r host; do\n  ssh "$host" uptime\ndone < hosts.txt', /^3: ssh reads the rest of the list that the loop in line 2/, 'while IFS= read -r host; do\n  ssh -n "$host" uptime\ndone < hosts.txt'],

    // functions and exit statuses
    ["greet\ngreet() {\n  echo hi\n}", /^2: greet is only defined further down, in line 3/, "greet() {\n  echo hi\n}\ngreet"],
    ["x=1\nlocal y=2", /^3: local only works inside a function/, "f() {\n  local y=2\n}"],
    ["return 1", /^2: return only works inside a function/, "exit 1"],
    ['f() {\n  return "done"\n}', /^3: return takes a number from 0 to 255/, 'f() {\n  echo "done"\n}'],
    ["exit 256", /^2: The exit status goes from 0 to 255, so 256 becomes 0/, "exit 255"],
    ['set -e\nf() {\n  local x=$(date)\n  echo "$x"\n}', /^4: With set -e, the script goes on if this command fails/, 'set -e\nf() {\n  local x\n  x=$(date)\n  echo "$x"\n}'],
    ["set -e\nn=0\n((n++))", /^4: With set -e, the script ends here when n is 0/, "set -e\nn=0\nn=$((n + 1))"],

    // commands
    ['cd "$1"\nrm *.tmp', /^2: If this folder doesn't exist, the script goes on in the wrong one/, 'cd "$1" || exit 1\nrm *.tmp'],
    ['find . -name "*.log" | xargs rm', /^2: xargs splits the names at spaces/, 'find . -name "*.log" -print0 | xargs -0 rm'],
    ['tmp=$(mktemp)\ntrap "rm $tmp" EXIT', /^3: In double quotes, the variable is filled in now/, "tmp=$(mktemp)\ntrap 'rm \"$tmp\"' EXIT"],
    ['printf "$1\\n"', /^2: The first text of printf is a pattern/, "printf '%s\\n' \"$1\""],
    ["today=`date`", /^2: `…` is the old way/, "today=$(date)"],
    ['dir=$1\nrm -rf "$dir"/*', /^3: If the variable dir is empty, the path starts at \//, 'dir=$1\nrm -rf "${dir:?}"/*'],
  ])("%j", (wrong, hint, right) => {
    expect(texts(wrong)).toContainEqual(expect.stringMatching(hint));
    expect(texts(right)).toEqual([]);
  });

  test("the first line", () => {
    const first = (script: string) => scriptHints(script).map((h) => `${h.lines}: ${plain(h.text)}`);
    expect(first("echo a\necho b\necho c\n")).toEqual([expect.stringMatching(/^1: The first line doesn't say which program/)]);
    expect(first("echo a\n")).toEqual([]);
    expect(first("\n#!/bin/bash\necho a\n")).toEqual([expect.stringMatching(/^2: The line with #! only counts if it's the very first/)]);
    expect(first(" #!/bin/bash\necho a\n")).toEqual([expect.stringMatching(/^1: The #! must be the first two characters/)]);
    expect(first('#!/bin/sh\nif [[ $1 == a* ]]; then echo a; fi\n')).toEqual([expect.stringMatching(/^1: .*only Bash knows: \[\[ \]\] \(line 2\)/)]);
    expect(first('#!/bin/sh\nx=(a b)\necho "${x[1]}"\n')).toEqual([expect.stringMatching(/lists in parentheses and \$\{x\[…\]\} \(line 2\)/)]);
    expect(first('#!/bin/sh\nif [ "$1" = a ]; then echo a; fi\n')).toEqual([]);
    // Somebody else's language isn't checked as if it were Bash.
    expect(first("#!/usr/bin/awk -f\n{ print $2 }\n")).toEqual([expect.stringMatching(/^1: The first line gives this script to awk/)]);
    expect(first("#!/usr/bin/env python3\nprint('$x')\n")).toEqual([expect.stringMatching(/to python3/)]);
  });

  test("the same mistake in several places is one hint", () => {
    expect(texts('cp $1 a\necho "$1"\ncp $1 b')).toEqual([expect.stringMatching(/^2,4: Without quotes, \$1/)]);
  });

  test("text isn't mistaken for code", () => {
    expect(texts("# for f in $(ls)\necho 'cp $1' # cp $1")).toEqual([]);
    expect(texts("cat <<'EOF'\ncp $1 `x` $nmae\nEOF\nname=a\necho \"$name\"")).toEqual([]);
    expect(texts("cat <<EOF\nDear $1, it's 5 o'clock\nEOF")).toEqual([]);
    expect(texts('awk \'{ sum += $2 } END { print sum }\' "$1"')).toEqual([]);
    expect(texts('echo "~/list.txt is missing"')).toEqual([]);
  });

  test("the body of a function can be in parentheses", () => {
    expect(texts('f() (\n  local x=$1\n  (cd /tmp && ls "$x")\n  return 3\n)\nf a')).toEqual([]);
    expect(texts("f() (\n  echo a\n)\nreturn 3")).toHaveLength(1);
  });

  test("a variable of a loop behind a pipe that nobody needs afterwards", () => {
    const loop = 'ls | while IFS= read -r f; do\n  name=${f%.txt}\n  echo "$name"\ndone';
    expect(texts(`${loop}\nname=$1\necho "$name"`)).toEqual([]);
    expect(texts(`one() {\n  ${loop}\n}\ntwo() {\n  local name=$1\n  echo "$name"\n}`)).toEqual([]);
    expect(texts(`${loop}\necho "last: $name"`)).toHaveLength(1);
  });

  test("a variable that can't contain spaces needs no quotes", () => {
    expect(texts('n=3\nhead -n $n list.txt\nif [ $n -gt 2 ]; then echo ok; fi')).toEqual([]);
    expect(texts('for i in {1..3}; do\n  touch $i.txt\ndone')).toEqual([]);
    expect(texts("sleep $((60 * 5))\nkill $!\nexit $?")).toEqual([]);
    expect(texts('x=$1\ny=$(date)\ncase $x in a) echo "$y" ;; esac\n[[ -n $x ]]')).toEqual([]);
  });

  test("a line that somebody has marked for ShellCheck is left alone", () => {
    expect(texts("# shellcheck disable=SC2086\nls $1")).toEqual([]);
  });

  test("strange and unfinished scripts don't break it", () => {
    for (const script of ["", "\n\n", "'", '"$(', "if [", "for", "case x in", "$((", "cat <<EOF", "}", ")", "`", "a=(", "[[", "((", "<", "\\", "\r\n", "f() {"]) expect(() => scriptHints(script), script).not.toThrow();
    // Every beginning of a long script, as it is while somebody types.
    const script = PLAYGROUND_EXAMPLES.map((e) => e.script).join("\n");
    for (let i = 0; i < script.length; i += 7) expect(() => scriptHints(script.slice(0, i))).not.toThrow();
  });

  test("the pages it links to exist", () => {
    const source = readFileSync("src/site/script-hints.ts", "utf8");
    const links = [...source.matchAll(/"\/((?:syntax|commands|errors|guides|howto)\/[a-z0-9-]+)\/"/g)].map((m) => m[1]);
    expect(links.length).toBeGreaterThan(50);
    expect(links.filter((l) => !existsSync(`content/${l}.md`))).toEqual([]);
  });

  // Hints that are wrong would teach the wrong thing. These scripts are known to be good:
  // they're proven in the machine, and the ones that ShellCheck looks at pass it.
  test("finds nothing to complain about in good scripts", () => {
    const wrong: string[] = [];
    const check = (name: string, script: string, except = /^$/) => {
      for (const h of scriptHints(script)) if (!except.test(plain(h.text))) wrong.push(`${name}:${h.lines}: ${h.text}`);
    };
    for (const { title, script } of PLAYGROUND_EXAMPLES) check(title, script);
    check("playground", PLAYGROUND_SETUP);
    // $EXPECTED and the like are set by the caller, and one check runs commands with eval.
    const known = /^The first line doesn't say|^If the variable EXPECTED|^eval runs text/;
    const files = globSync(["{challenges,practice}/*/{setup,check}.sh", "scripts/*.sh"]);
    expect(files.length).toBeGreaterThan(400);
    for (const file of files) check(file, readFileSync(file, "utf8"), known);
    // The scripts that the solutions write into files.
    for (const file of globSync("{challenges,practice}/*/solution.sh"))
      for (const [, , script] of readFileSync(file, "utf8").matchAll(/<<-?\s*'(\w+)'[^\n]*\n(#!\/bin\/bash\n[\s\S]*?)\n\1\n/g)) check(file, `${script}\n`, /^If this folder doesn't exist/);
    expect(wrong).toEqual([]);
  });
});

test("the pages about what Bash says when it can't read a script", () => {
  const message = (script: string) => spawnSync("bash", ["-n", "-c", script], { encoding: "utf8" }).stderr;
  expect(syntaxErrorPage(message("for f in *; do\necho a\ndone\ndone"))).toBe("/errors/unexpected-token/");
  expect(syntaxErrorPage(message("if true; then\necho a"))).toBe("/errors/unexpected-end-of-file/");
  expect(syntaxErrorPage(message('echo "a'))).toBe("/errors/unexpected-eof-matching/");
  expect(syntaxErrorPage(message("if [[ a b ]]; then echo a; fi"))).toBe("/errors/conditional-binary-operator/");
  expect(syntaxErrorPage("")).toBeUndefined();
});
