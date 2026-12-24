---
title: A style for Bash scripts
description: "Write Bash that others can read: names, indentation, quotes, functions, comments, long lines, and the programs that look after it, shfmt and ShellCheck."
category: Write better scripts
keywords: [bash style guide, google shell style guide, shell script best practices, shfmt, format bash script, bash formatter, bash naming conventions, bash indentation, shellcheck vscode, pre-commit hook shell script, editorconfig, code style]
related: [guides/script-template, guides/pitfalls, guides/bigger-scripts, guides/test-your-scripts, guides/bash-or-python, guides/quoting, syntax/local-variables, guides/git-basics]
exercises: [spot-the-typo, function-inputs, keep-it-together]
setup: |
  mkdir -p 'my photos' copy
  head -c 900000 /dev/zero > 'my photos/desk lamp.jpg'
  head -c 1000 /dev/zero > 'my photos/icon.jpg'
  printf 'x' > 'my photos/upload.tmp'
---

- Two spaces for each level, `then` and `do` on the same line as `if` and `for`.
- Quotes around every variable: `"$file"`. `[[ ]]` for text and files, `(( ))` for numbers, `$( )` for the result of a command.
- Names of your own in small letters: `photo_count`. Capitals only for what other programs should see.
- The work in functions, their variables `local`, and `main "$@"` as the last line.
- Messages to the error output with `>&2`, and an exit status that isn't 0 after a failure.
- `shfmt` looks after the format, and ShellCheck after mistakes.

This script follows all of it:

```run
cat > big-photos <<'END'
#!/usr/bin/env bash
# big-photos: lists the photos in a folder that are larger than a limit
# Usage: big-photos FOLDER [KILOBYTES]
set -euo pipefail

# size_kb FILE: prints its size in kilobytes, rounded up
size_kb() {
  local file=$1 bytes
  bytes=$(stat -c %s -- "$file")
  echo $(( (bytes + 1023) / 1024 ))
}

main() {
  local folder=${1:-} limit=${2:-500}
  local photo size

  if [[ ! -d $folder ]]; then
    echo "big-photos: there is no folder '$folder'" >&2
    exit 1
  fi
  for photo in "$folder"/*.jpg; do
    [[ -e $photo ]] || continue # the folder has no photos
    size=$(size_kb "$photo")
    if (( size > limit )); then
      echo "$size KB  $photo"
    fi
  done
}

main "$@"
END
bash big-photos 'my photos'
```

```output
879 KB  my photos/desk lamp.jpg
```

The parts around the work, such as help, options and clean-up, are in the [template](/guides/script-template/).

## Rules that prevent mistakes

These aren't a matter of taste. Break them, and one day the script does something wrong.

| Write | Not | Because |
|---|---|---|
| `rm -- "$file"` | `rm $file` | without quotes, a name with a space becomes [two names](/guides/quoting/). Without `--`, `-r.txt` is taken for options |
| `[[ $answer == yes ]]` | `[ $answer = yes ]` | with an empty answer, `[` gives an error |
| `(( count > 9 ))` | `[[ $count > 9 ]]` | the second one compares text, and there 10 comes before 9 |
| `today=$(date +%F)` | ``today=`date +%F` `` | inside backticks, a backslash means something else, and a second pair needs backslashes |
| `if a; then b; else c; fi` | `a && b \|\| c` | `c` also runs when `b` fails |
| `local x`, then `x=$(cmd)` | `local x=$(cmd)` | the second one hides that `cmd` failed |
| `printf '%s\n' "$text"` | `echo "$text"`, for text from outside | `echo` takes a text such as `-n` for an option |
| `echo "no file" >&2; exit 1` | `echo "no file"; exit` | otherwise the message lands in the result, and the caller thinks that all went well |

[20 Bash pitfalls](/guides/pitfalls/) shows for most of them what happens. The script above has no quotes in `[[ -d $folder ]]` and
`file=$1`: inside `[[ ]]` and `(( ))` and after `name=`, Bash doesn't split a value. If you aren't sure, write the quotes. Only a
pattern after `==`, such as `*.jpg`, and a regular expression after `=~` must stay without them.

**Small letters for your own names** belong here too. Write `PATH=/srv/photos` because you need a name for a path, and the next line
says `ls: command not found`: `PATH` belongs to the system. So do `HOME`, `USER`, `SECONDS`, `RANDOM` and others, all in capitals.

## Names

- **Functions do something**, so begin with a verb: `send_invoice`. If they answer yes or no, the name should read well after `if`:
  `is_open`, `has_stock`.
- **Variables are things:** `invoice`. Lists are in the plural, which makes loops readable: `for photo in "${photos[@]}"`.
- **Say the unit**: `size_kb`, `timeout_seconds`. Nobody can guess it from `size`.
- **Commands that people type** have no ending: `big-photos`. If you write it again in another language one day, the name stays right.
  Files that are only read with `source` end in `.sh`.

## Comments say why

The code says what happens. A comment is for what you can't see there. Behind `count=$(( count - 1 ))`, "subtract 1 from count" says
nothing new. "The first line has the titles" does.
The first lines say what the script is for and how to call it. Above a function, one line is usually enough: its arguments and what
comes back, as with `size_kb`.

## Long lines

Keep lines to about 80 characters, so that two files fit next to each other. Break a pipeline after the `|`, then you need no
backslash:

```sh
grep ' 404 ' access.log |
  awk '{ print $7 }' |
  sort | uniq -c | sort -rn
```

For a command with many options, take an [array](/syntax/arrays/). Then each option can have its own line and a comment. With a backslash
at the end of each line, comments aren't possible.

```run
options=(
  --archive
  --exclude='*.tmp' # uploads that aren't complete
)
rsync "${options[@]}" 'my photos/' copy/
ls copy
```

```output
'desk lamp.jpg'   icon.jpg
```

In scripts, prefer the long names of options, such as `--exclude`. You type them once, and others read them many times. On a Mac, many
commands only know the short ones.

## Matters of taste, and what Google does

For these, any choice works, as long as the whole project makes the same one. The best-known set of rules is
[Google's Shell Style Guide](https://google.github.io/styleguide/shellguide.html). It agrees with this page on two spaces, lines of
80 characters, quotes, `[[ ]]`, `(( ))`, `$( )`, `local`, `main`, and where `then` and `do` go. The rest:

| Subject | Here | Google |
|---|---|---|
| Variables | `"$file"`, brackets only where needed: `"${file}_old"` | `"${file}"`, but `"$1"` |
| Constants | small letters | `CAPITALS`, with `readonly` |
| First line | `#!/usr/bin/env bash`, or `#!/bin/bash` for Linux only | `#!/bin/bash` |
| Long pipelines | `\|` at the end of the line | `\` at the end, `\|` at the start of the next line |
| Names of files | `big-photos` | `big_photos` or `bigphotos` |
| Comments on functions | one line | a block with variables used, arguments, output and exit status |

In somebody else's script, keep the style that's there. Google's guide says the same.

## shfmt puts it in order

`shfmt` reads a script and writes it again with the right spaces and line breaks. It's a package on Ubuntu (`sudo apt install shfmt`)
and in Homebrew. (It isn't on this practice machine. We ran it, ShellCheck and the script for Git below on Ubuntu 24.04 and 26.04.)

`-d` shows what it would change, and changes nothing. Lines with `-` are the old ones, lines with `+` the new ones:

```
$ shfmt -d -i 2 -ci list.sh
--- list.sh.orig
+++ list.sh
@@ -1,7 +1,5 @@
 #!/bin/bash
-for F in `ls $1/*.jpg`
-do
-SIZE=`stat -c %s $F`
-if [ $SIZE -gt 512000 ]
-then echo $F: $SIZE; fi
+for F in $(ls $1/*.jpg); do
+  SIZE=$(stat -c %s $F)
+  if [ $SIZE -gt 512000 ]; then echo $F: $SIZE; fi
 done
```

`shfmt -w -i 2 -ci list.sh` writes it into the file, without a copy of the old one. `-i 2` means two spaces, `-ci` indents the choices of a
`case`. Add `-sr` if you like a space in `> file`, as on this site. There's no option for the spaces inside `(( ))`: it takes them away.

The mistakes are all still there: no quotes, and `ls` in a loop. That's the work of [ShellCheck](/guides/test-your-scripts/), which
finds eight problems in the old version. It doesn't care about spaces, so you need both.

Put the options into a file `.editorconfig` in the folder of the project. Then `shfmt -d .` is enough, and many editors read it too:

```ini
[*.sh]
indent_style = space
indent_size = 2
switch_case_indent = true
space_redirects = true
```

If you give options as well, such as `-i 2`, `shfmt` doesn't read this file. For scripts without an ending, repeat the lines
under `[[shell]]`.

## Before each commit

Git can run a script before each [commit](/guides/git-basics/), and refuses the commit if the script fails. Such a script is called a
hook. Save this as `.githooks/pre-commit`:

```sh
#!/usr/bin/env bash
set -euo pipefail
mapfile -d '' -t scripts < <(
  git diff --cached --name-only --diff-filter=ACMR -z -- '*.sh'
)
if (( ${#scripts[@]} > 0 )); then
  shfmt -d "${scripts[@]}"
  shellcheck "${scripts[@]}"
fi
```

Make it executable with `chmod +x`, and switch it on with `git config core.hooksPath .githooks`. (`mapfile -d` needs Bash 4.4 or newer.)
It has gaps:

- It only looks at files that end in `.sh`, not at a command such as `big-photos`.
- It reads the file in your folder. If you repair it and forget to `git add` it again, the check is happy, and the old version with the
  mistake goes into the commit.
- Everybody who clones the project has to switch it on once, and `git commit --no-verify` skips it.

So let [the server check](/guides/test-your-scripts/#let-a-machine-do-it) as well.

## In the editor

In VS Code, the extension **ShellCheck** (`timonwong.shellcheck`) underlines mistakes while you type, and contains the program.
The extension **shell-format** (`foxundermoon.shell-format`) uses `shfmt`, and downloads it by itself. These settings let it work each
time you save:

```json
{
  "[shellscript]": {
    "editor.defaultFormatter": "foxundermoon.shell-format",
    "editor.formatOnSave": true
  },
  "shellformat.useEditorConfig": true
}
```

With Microsoft's extension **Remote - SSH**, you edit the files on a server in the same way. (All this is from the documentation of
the extensions.)

## When to stop writing Bash

Google's limit is 100 lines, or less if the logic is complicated or speed matters. We'd look less at the length than at
[these signs](/guides/bigger-scripts/#when-its-time-for-something-else): tables made of arrays, JSON that you change, calculations
with decimals. [Bash or Python?](/guides/bash-or-python/) compares the two.

## Usual mistakes

- **New format and new code in one commit.** Nobody finds the one line that matters among 300 with other spaces. Make two commits.
- **`shfmt -w .` in a folder without Git.** It changes every script below. Look first with `shfmt -l .`, which lists them.
- **`reached EOF without closing quote`**: `shfmt` can't read the script, because a quote is missing. It changes nothing then.
