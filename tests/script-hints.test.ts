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

    // Bash stops at the cd here, and at a calculation that gives 0.
    ["cd /srv/app\nmake", /^2: If this folder doesn't exist/, "set -Eeuo pipefail\ncd /srv/app\nmake"],
    ['if [ $(ps -o pid= -p "$1")=5 ]; then echo ok; fi', /spaces around the =/, 'if [ "$(ps -o pid= -p "$1")" ]; then echo ok; fi'],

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

    // what looks right at first sight
    ['if [ "$1"=5 ]; then echo five; fi', /^2: There must be spaces around the =\. Without them, .* always true/, 'if [ "$1" = 5 ]; then echo five; fi'],
    ["a=1\nif [[ $a=$1 ]]; then echo same; fi", /^3: There must be spaces around the =/, 'a=1\nif [[ $a = "$1" ]]; then echo same; fi'],
    ['if [ -z"$1" ]; then echo empty; fi', /^2: There must be a space behind -z/, 'if [ -z "$1" ]; then echo empty; fi'],
    ['if [ "$1" === 5 ]; then echo five; fi', /^2: Bash has no ===/, 'if [ "$1" = 5 ]; then echo five; fi'],
    ['if [ "$1" >= 5 ]; then echo big; fi', /^2: .*creates a file called =\. For numbers, write -ge/, 'if [ "$1" -ge 5 ]; then echo big; fi'],
    ["count=4\nif [ count -gt 3 ]; then echo big; fi", /^3: count is only a text here.*Write "\$count"/, 'count=4\nif [ "$count" -gt 3 ]; then echo big; fi'],
    ["nums=(1, 2, 3)", /^2: The elements of a list are separated by spaces only/, "nums=(1 2 3)"],
    ['fruits=(apple pear)\necho "$fruits[1]"', /^3: Without braces, \$fruits\[1\] is the first element with the text \[1\] behind it/, 'fruits=(apple pear)\necho "${fruits[1]}"'],
    ["a=5\nb=3\nc=$a+$b", /^4: Bash doesn't calculate here: c becomes a text with a \+ in it\. Write c=\$\(\(a \+ b\)\)/, "a=5\nb=3\nc=$((a + b))"],
    ["i=0\ni=i+1", /^3: Bash doesn't calculate here/, "i=0\ndeclare -i i\ni=i+1"],
    ['rm "*.tmp"', /^2: In quotes, the star isn't replaced by file names: rm looks for/, "rm ./*.tmp"],
    ['cat "$1/*.txt"', /^2: In quotes, the star isn't replaced/, 'cat "$1"/*.txt'],
    ['echo hello | read -r x\necho "$x"', /^2: After a \|, read runs in a process of its own, so x is lost right away/, 'read -r x < <(echo hello)\necho "$x"'],
    ["name=Ada\nmkdir '$name'", /^3: In single quotes, \$name is taken as it is/, 'name=Ada\nmkdir "$name"'],
    ["f() {\n  return -1\n}", /^3: The exit status goes from 0 to 255, so -1 becomes 255/, "f() {\n  return 1\n}"],
    ["find . -name *.$1", /^2: Put the pattern in quotes: -name "\*\.\$1"/, 'find . -name "*.$1"'],
    ["if true; then\n  cat <<EOF\nhello\n  EOF\nfi", /^5: Only a line with nothing but EOF ends the text that begins in line 3/, "if true; then\n  cat <<EOF\nhello\nEOF\nfi"],
    ["cat <<EOF\nhello", /^2: The text that begins here has no end/, "cat <<EOF\nhello\nEOF"],
    ['while read -r h; do ssh "$h" uptime; done < hosts.txt', /^2: ssh reads the rest of the list that the loop in line 2/, 'while read -r h; do ssh -n "$h" uptime; done < hosts.txt'],
    ["cat list.txt |\nwhile read -r l; do\n  last=$l\ndone\necho \"$last\"", /^3: After a \|, the loop runs in a process of its own: what it does to last/, 'while read -r l; do\n  last=$l\ndone < list.txt\necho "$last"'],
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

  test("a = inside of a command's output isn't a comparison", () => {
    for (const test of ['[[ $(lsblk --output=NAME) ]]', '[[ $(( a == b )) ]]', "[[ `ps -o pid= -p 5` ]]", '[ $(ps -o pid= -p "$1") ]'])
      expect(texts(`if ${test}; then echo ok; fi`).join(" "), test).not.toContain("spaces around");
    expect(texts('if [ "$(id -u)"=0 ]; then echo ok; fi').join(" ")).toContain("spaces around the =");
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

  // Each of these was once called a mistake, and the advice would have broken it.
  test.each([
    // The star itself, two values that may be the same, a wrapper for a command.
    'case $1 in *) op=$2 ;; esac\nif [[ $op == "*" ]]; then echo times; elif [[ $op == "?" ]]; then echo help; fi',
    'if [ "$1" != "$2" ] || [ "$1" != "$3" ]; then echo "not all the same"; fi',
    'if [[ $1 != *.jpg || $1 != big_* ]]; then echo ok; fi',
    'ls /tmp\nls() { command ls -l "$@"; }',
    "greet() { echo hi; }\ngreet\ngreet() { echo hello; }\ngreet",
    // ssh has an input of its own, or the loop reads from somewhere else.
    'while IFS= read -r host; do\n  ssh "$host" bash <<\'E\'\nuptime\nE\ndone < hosts.txt',
    'while IFS= read -r host; do\n  echo x | ssh "$host" cat\ndone < hosts.txt',
    'while IFS= read -r host <&3; do\n  ssh "$host" uptime\ndone 3< hosts.txt',
    'while IFS= read -r -u 3 host; do\n  ssh "$host" uptime\ndone 3< hosts.txt',
    'while read -r name; do echo "$name"; done < names.txt\nssh web1 uptime',
    'for host in web1 web2; do\n  ssh "$host" uptime\ndone',
    // Commands for later, and for another shell.
    "trap 'cleanup' EXIT\ncleanup() { echo bye; }",
    'eval "$1=red"',
    'sh -c "ls ${1:-/tmp}"',
    'trap "echo \\$?" EXIT',
    // Numbers, and lists of them.
    "if [ $EUID -ne 0 ]; then echo no; fi\necho $RANDOM",
    "sleep 30 &\nsleep 30 &\nkill $(jobs -p)",
    "docker stop $(docker ps -q)\nsudo apt-get install -y $(cat packages.txt)",
    "log::info() {\n  local message=$1\n  echo \"$message\"\n  return 0\n}\nlog::info hi",
    "declare -A price1=([tea]=2 [milk]=1)\necho \"${price1[tea]}\"",
    // printf: colours, a width, a dollar sign.
    "RED='\\033[0;31m'\nNC='\\033[0m'\nprintf \"${RED}error${NC}\\n\"",
    'width=10\nprintf "%${width}s\\n" "$1"',
    'printf "That costs \\$5 each\\n"',
    // A loop behind a pipe that changes nothing that is needed later.
    'max=10\nseq 5 | while read -r i; do echo "step $i, max=$max"; done\necho "max was $max"',
    'n=5\nls | while read -r f; do\n  # n=5\n  echo "$f"\ndone\necho "$n"',
    'cat hosts | while read -r h; do\n  base=${h%.txt}\n  echo "$base"\ndone\nfor base in a b; do echo "$base"; done',
    'ls | while read -r f; do\n  size=${#f}\n  echo "$size"\ndone\nread -rp "Size: " size\necho "$size"',
    "find . -name '*.jpg' | xargs -I{} cp {} /backup/",
    // Text that looks like code.
    "cat > gen.sh <<'EOF'\n[ $x != a ] || [ $x != b ]\ncat list | while read -r x; do\n  count=1\ndone\necho \"$count\"\nEOF",
    'version=$1\nbuild=$2\nfull=$version+$build\necho "$full"',
    'dir=$1/$2\nls "$dir"',
  ])("nothing is wrong with %j", (script) => {
    expect(texts(script)).toEqual([]);
  });

  test("the line in a text over several lines", () => {
    expect(texts("message=hi\ncat <<EOF\nHello,\n\nthis is a letter.\n$mesage\nEOF")).toEqual([expect.stringMatching(/^7: \$mesage is never set/)]);
    expect(texts('count=1\necho "first\nsecond $count\nthird $coutn"')).toEqual([expect.stringMatching(/^5: \$coutn is never set/)]);
    expect(texts('echo "Files: $(ls | wc -l)\nFolders: 3\nSize: $(du -sh $1)"')).toEqual([expect.stringMatching(/^4: Without quotes, \$1 is split/)]);
  });

  test("what read gives a variable may contain spaces", () => {
    expect(texts("read -r name\nrm $name")).toEqual([expect.stringMatching(/^3: Without quotes, \$name is split/)]);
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
  expect(syntaxErrorPage(message("if true; then\n  cat <<EOF\nhello\n  EOF\nfi").split("\n")[0])).toBe("/errors/unexpected-end-of-file/");
  expect(syntaxErrorPage("")).toBeUndefined();
});
