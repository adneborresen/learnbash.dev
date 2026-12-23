---
title: grep
description: Prints the lines of files that match a pattern.
category: Searching
keywords: [search in files, find text, filter lines, regular expression, egrep, exclude directory, find file by content, only errors in log, multiple strings, grep or, grep and, grep not]
usage: grep [OPTION]... PATTERN [FILE]...
options:
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-v", "--invert-match"]
    text: Print the lines that do not match.
  - flags: ["-n", "--line-number"]
    text: Show each line's number in front of it.
  - flags: ["-c", "--count"]
    text: Print how many lines match instead of the lines.
  - flags: ["-l", "--files-with-matches"]
    text: Print only the names of files that contain a match.
  - flags: ["-r", "--recursive"]
    text: Search all files in a folder and the folders inside it.
  - flags: ["-w", "--word-regexp"]
    text: Match whole words only.
  - flags: ["-o", "--only-matching"]
    text: Print only the matching part of each line.
  - flags: ["-E", "--extended-regexp"]
    text: Use extended regular expressions, where + ? | ( ) { } have a special meaning.
  - flags: ["-F", "--fixed-strings"]
    text: Take the pattern as plain text, without special characters.
  - flags: ["-q", "--quiet"]
    text: Print nothing; only the exit status says whether something matched.
  - flags: ["-e", "--regexp"]
    arg: PATTERN
    text: Search for this pattern. Can be given several times, and allows a pattern that starts with a dash.
  - flags: ["-A", "--after-context"]
    arg: NUM
    text: Also print NUM lines after each match.
  - flags: ["-B", "--before-context"]
    arg: NUM
    text: Also print NUM lines before each match.
  - flags: ["-C", "--context"]
    arg: NUM
    text: Also print NUM lines before and after each match.
  - flags: ["--include"]
    arg: GLOB
    text: With -r, only search files whose name matches, such as '*.log'.
related: [guides/which-text-tool, guides/regular-expressions, commands/find, guides/modern-tools]
exercises: [which-log-broke, how-many-errors, save-the-evidence, emails-in-a-mess, find-the-setting, no-blank-lines, no-comments]
setup: |
  mkdir -p site/css
  cat > app.log <<'EOF'
  08:01 INFO  shop started
  08:14 ERROR payment: card refused
  08:15 INFO  payment retried
  08:40 WARN  stock low: desk lamp
  09:02 Error search: timeout after 5.0 s
  09:03 INFO  search restarted
  EOF
  printf '<h1>Shop</h1>\n<!-- TODO: opening hours -->\n' > site/index.html
  printf 'h1 { color: navy } /* TODO: dark mode */\n' > site/css/main.css
---

## Find lines

Give the pattern first, then one or more files. `grep` prints every line that contains the pattern.

```run
grep ERROR app.log
```

```output
08:14 ERROR payment: card refused
```

Case matters. `-i` finds `Error` as well, and `-n` shows where the lines are:

```run
grep -in error app.log
```

```output
2:08:14 ERROR payment: card refused
5:09:02 Error search: timeout after 5.0 s
```

Quote the pattern when it contains spaces or characters that mean something to the shell. Without
quotes, `grep card refused app.log` looks for `card` in a file called `refused`.

```run
grep 'card refused' app.log
```

```output
08:14 ERROR payment: card refused
```

## Leave lines out, or count them

```run
grep -v INFO app.log
grep -c INFO app.log
```

```output
08:14 ERROR payment: card refused
08:40 WARN  stock low: desk lamp
09:02 Error search: timeout after 5.0 s
3
```

`-c` counts lines, not matches: a line with two matches counts once. To count matches, print each on
its own line with `-o` and count those: `grep -o ERROR app.log | wc -l`.

## Search in many files

`-r` searches a whole folder and shows the file name in front of each line. `-l` prints only the names.

```run
grep -r TODO site
grep -rl TODO site
```

```output
...
site/index.html:<!-- TODO: opening hours -->
...
site/index.html
...
```

## See what happened around a match

```run
grep -A 1 payment: app.log
```

```output
08:14 ERROR payment: card refused
08:15 INFO  payment retried
```

## Patterns

The pattern is a regular expression: some characters have a special meaning. The most useful ones:

| Pattern | Matches |
|---|---|
| `^08` | `08` at the start of a line |
| `s$` | `s` at the end of a line |
| `5.0` | `5`, any character, `0` |
| `[0-9]` | one digit |
| `lo.*lamp` | `lo`, then anything, then `lamp` |

With `-E`, `|` means "or" and `+` means "one or more":

```run
grep -E 'ERROR|WARN' app.log
```

```output
08:14 ERROR payment: card refused
08:40 WARN  stock low: desk lamp
```

For lines with **both** words, let a second `grep` search in what the first one found: `grep ERROR app.log | grep payment`. For lines
with one word but not the other, `grep ERROR app.log | grep -v payment`.

The [tester for regular expressions](/regex/) shows what a pattern finds, and says what each part of it
means.

A dot matches any character. To search for a real dot, or for any text without special characters,
use `-F`: `grep -F '5.0' app.log`.

## In scripts

`grep` succeeds (exit status 0) when it found something, fails with 1 when nothing matched, and with
2 when something went wrong, such as a missing file. With `-q` it prints nothing, so an `if` can use it:

```run
if grep -q ERROR app.log; then echo "there were errors"; fi
```

```output
there were errors
```

## Usual mistakes

- **Nothing happens and there's no prompt.** Without a file name, `grep` waits for text from the
  keyboard. Press Ctrl+C and add the file.
- **A pattern that starts with a dash** looks like an option. Write `grep -e '-v' FILE` or
  `grep -- '-v' FILE`.
- **`grep *.log ERROR`**: the pattern comes first, the files last.
