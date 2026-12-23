---
title: What the symbols mean
description: "The symbols of Bash with their names and meanings: $, |, &, &&, ;, !, #, ~, *, quotes, and all kinds of brackets. Look it up here, because search engines can't."
category: Start here
keywords: [special characters, bash symbols, bash operators, list of special characters, what does this symbol mean, metacharacters, punctuation, brackets, dollar sign, double brackets, ampersand]
related: [howto/type-special-characters, guides/quoting, guides/how-bash-reads-a-line, guides/cheat-sheet, syntax/special-variables, syntax/escape]
exercises: []
---

Search engines ignore most symbols. So look for the first character of what you've seen, and follow the link.

To use one of them as an ordinary character, put it in [single quotes](/syntax/quoting/): `echo 'Fish & chips'`. If your keyboard
hides one, see [how to type it](/howto/type-special-characters/).

## $ dollar

| You see | It means |
|---|---|
| `$name`, `${name}` | the value of a [variable](/syntax/variables/) |
| `${name:-x}`, `${name%.txt}` | the value, [changed on the way](/syntax/parameter-expansion/) |
| `${#name}` | [how long](/syntax/string-operations/) the value is |
| `"${names[@]}"` | all values of an [array](/syntax/arrays/) |
| `$(date)` | the output of a command: [command substitution](/syntax/command-substitution/) |
| `$((2 + 3))` | the result of a [calculation](/syntax/arithmetic/) |
| `$1`, `$2`, `$#`, `"$@"` | what was typed [behind the script's name](/syntax/positional-parameters/), and how much |
| `$?` | whether the last command worked: its [exit status](/syntax/exit-status/) |
| `$$`, `$!`, `$0`, `$_` | [special variables](/syntax/special-variables/) that Bash fills in |
| `$'a\tb'` | text in which `\t` and `\n` [become a tab and a new line](/syntax/ansi-c-quoting/) |
| `$` at the start of a line | the [prompt](/guides/open-a-terminal/#check-that-its-bash). Don't type it |

## | pipe

| You see | It means |
|---|---|
| `sort \| uniq` | the output of the first goes into the second: a [pipe](/syntax/pipe/) |
| `cd shop \|\| exit` | "or": the second runs [only if the first fails](/syntax/and-or/) |
| `make \|& less` | like a pipe, with the [error messages](/syntax/redirect-errors/) too |
| `yes\|y)` | "or" inside [`case`](/syntax/case/), and in [regular expressions](/guides/regular-expressions/) |

## & ampersand

| You see | It means |
|---|---|
| `sleep 60 &` | runs [in the background](/syntax/background/) |
| `make && make install` | "and": the second runs [only if the first works](/syntax/and-or/) |
| `2>&1` | error messages go [where the output goes](/syntax/redirect-errors/) |
| `&> all.log` | output and error messages [into a file](/syntax/redirect-errors/) |

## < > angle brackets

| You see | It means |
|---|---|
| `ls > list.txt` | output [into a file](/syntax/redirect-output/). What was in it is lost |
| `ls >> list.txt` | output at the end of a file |
| `2> errors.txt` | [error messages](/syntax/redirect-errors/) into a file |
| `sort < list.txt` | input [from a file](/syntax/redirect-input/) |
| `<<END` | the next lines, up to `END`, are the input: a [here-document](/syntax/here-document/) |
| `<<< "$name"` | this text is the input: a [here-string](/syntax/here-string/) |
| `<(sort a.txt)` | the output of a command [in place of a file](/syntax/process-substitution/) |
| `<name>` in a manual | write a name here, without the brackets |

## ( ) round brackets

| You see | It means |
|---|---|
| `(cd /tmp; ls)` | runs in a copy of the shell: a [subshell](/syntax/subshell/) |
| `greet() { … }` | makes a [function](/syntax/functions/) |
| `names=(Ada Mia)` | makes an [array](/syntax/arrays/) |
| `((count++))` | [calculates](/syntax/arithmetic/), and prints nothing |

## { } curly brackets, braces

| You see | It means |
|---|---|
| `{1..5}`, `{jpg,png}` | becomes [several words](/syntax/brace-expansion/) |
| `{ date; ls; } > log` | [several commands](/syntax/command-group/) that share one redirection |
| `{}` with `find` or `xargs` | [the file that was found](/commands/find/) |

## [ ] square brackets

| You see | It means |
|---|---|
| `[ -f a.txt ]` | a [test](/syntax/test/): it's a command, so it needs the spaces |
| `[[ $name == A* ]]` | the [better test](/syntax/test/) of Bash |
| `[abc]*`, `[0-9]` | [one of these characters](/syntax/glob/) in a file name |
| `[!0-9]`, `[^0-9]` | any character [except these](/syntax/glob/) |
| `${names[0]}` | one value of an [array](/syntax/arrays/) |
| `[OPTION]` in a manual | [may be left out](/guides/get-help/) |

## Quotes

| You see | It means |
|---|---|
| `'…'` | everything is [taken as it is](/syntax/quoting/) |
| `"…"` | one piece, in which [`$` still works](/syntax/quoting/) |
| `` `date` `` | an older form of [`$(date)`](/syntax/command-substitution/). These are backticks, not quotes |

## * ? wildcards

| You see | It means |
|---|---|
| `*.txt` | all files that end in `.txt`: a [wildcard](/syntax/glob/) |
| `photo?.jpg` | exactly one character, whatever it is |
| `**/*.txt` | also in the folders below, [if that's switched on](/syntax/glob/) |
| `3 * 4` in `$(( ))` | [times](/syntax/arithmetic/) |
| `ab*` in a regular expression | [the `b` as often as you like](/guides/wildcards-and-regular-expressions/). That's something else |

## Folders: / . .. ~ -

| You see | It means |
|---|---|
| `/` | the top of [all folders](/guides/linux-folders/), and what stands between them |
| `.` | the folder that you're in |
| `..` | the folder above it |
| `~` | your home folder |
| `cd -` | [back to the folder](/commands/cd/) where you were before |
| `./backup.sh` | the script [in this folder](/guides/your-first-script/#run-it-by-its-name) |
| `. settings.sh` | reads a file as if you had typed it: [`source`](/commands/source/) |

## All the others

| You see | It means |
|---|---|
| `# text` | a [comment](/syntax/comments/): Bash skips it |
| `# apt update` in instructions | often the prompt of `root`. Type only what comes after it, [with `sudo`](/commands/sudo/) |
| `#!/bin/bash` | the first line of a script: [which program runs it](/syntax/shebang/) |
| `date; ls` | [one after the other](/syntax/semicolon/) |
| `;;` | the end of a case in [`case`](/syntax/case/) |
| `\` | the next character is [ordinary](/syntax/escape/) |
| `\` at the end of a line | the command [goes on in the next line](/syntax/line-continuation/) |
| `! grep -q x a.txt` | [turns the result around](/syntax/if/) |
| `!!`, `!42` | the last command, or number 42 [of the history](/commands/history/) |
| `=` | [stores a value](/syntax/variables/), without spaces around it. In `[ ]`, it [compares](/syntax/compare-strings/) |
| `==`, `!=`, `=~` | equal, not equal, [fits a pattern](/syntax/regex-match/) |
| `+=` | adds [to the end](/syntax/variables/) |
| `:` | [does nothing](/commands/true/), successfully |
| `-l`, `--all` | an [option](/guides/command-line-options/) of a command |
| `--` alone | [no more options](/howto/delete-a-file-with-a-strange-name/): what follows are names |
| `-` in place of a file | often [the input](/commands/paste/) |
| `%1` | [job](/commands/jobs/) number 1 |
| `ada@web01` | the user `ada` on the machine [`web01`](/commands/ssh/) |
| `^C` on the screen | somebody pressed [Ctrl+C](/guides/keyboard-shortcuts/) |

## A line taken apart

```run
cd /tmp && (printf 'b\na\n' | sort > "$HOME/list.txt") || echo failed; cat ~/list.txt
```

```output
a
b
```

`&&` goes on only if `cd` worked. The brackets make a subshell. `|` hands two lines to `sort`, `>` writes into a file, and `$HOME` is
filled in although it's in double quotes. `||` would report a failure, `;` ends that part, and `~` is again your home folder.

The [explainer](/explain/) does the same with any line that you paste.
