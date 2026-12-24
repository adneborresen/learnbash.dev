---
title: "Wildcards and regular expressions: which is which?"
description: Wildcards match file names, regular expressions match text. The star means something different in each. How to tell them apart.
category: Understand the shell
keywords: [glob vs regex, asterisk, pattern matching, star in grep, regex tutorial, find name pattern, wildcard characters]
related: [syntax/glob, guides/regular-expressions, commands/grep, syntax/regex-match, commands/find, commands/sed, guides/which-text-tool]
exercises: [the-interns-logs, match-one-character, any-digit, how-many-times, dates-turned-round, emails-in-a-mess, mask-the-cards]
setup: |
  cd "$LEARNER_HOME"
  touch app.log app.log.1 app.log.2 shop.log report-05.txt report-06.txt report-12.txt
  cat > orders.txt <<'EOF'
  1041 lamp   shipped
  1042 clamp  open
  1043 lamps  open
  204  bookend shipped
  EOF
---

There are two languages for patterns, and they share characters. Beginners mix them up because `*`
is in both and means something else in each.

| | Wildcards (globs) | Regular expressions |
|---|---|---|
| Describe | Names of files | Text in a line |
| Used by | Bash itself, `find -name`, `case`, `[[ == ]]` | `grep`, `sed`, `awk`, `less`, `[[ =~ ]]` |
| Any text | `*` | `.*` |
| Any one character | `?` | `.` |
| One of these | `[abc]` | `[abc]` |
| None of these | `[!abc]` | `[^abc]` |
| A real dot | `.` | `\.` |
| Must match | The whole name | Any part of the line |

## Wildcards: for names

Bash replaces a word with `*`, `?` or `[…]` by the names of the files that match, before the command
starts.

```run
ls *.log
ls app.log.?
ls report-0[1-6].txt
```

```output
app.log  shop.log
app.log.1  app.log.2
report-05.txt  report-06.txt
```

`*` stands for any number of characters, also none. It has to fit the whole name, so `app.log.1`
isn't in the first list: it doesn't end in `.log`.

Try a wildcard with `ls` or `echo` before you give it to `rm` or `mv`. The pattern expands the same
way there.

The details are on the page about [wildcards](/syntax/glob/): hidden files, `**` and what happens
when nothing matches.

## Regular expressions: for text

`grep` prints the lines in which the pattern occurs somewhere:

```run
grep 'lamp' orders.txt
```

```output
1041 lamp   shipped
1042 clamp  open
1043 lamps  open
```

`clamp` and `lamps` are in the list too. A regular expression doesn't have to fit the whole line. To
say where it has to be, use anchors:

| Written | Means |
|---|---|
| `^` | The beginning of the line |
| `$` | The end of the line |
| `\b` | The beginning or end of a word |

```run
grep 'open$' orders.txt
grep '\blamp\b' orders.txt
```

```output
1042 clamp  open
1043 lamps  open
1041 lamp   shipped
```

When you give a regular expression to a command, always put it in single quotes. Otherwise Bash may
take its `*` or `$` for its own.

## How often?

In a regular expression, `*` doesn't stand for anything by itself. It says how often **the character
before it** may appear:

| Written | The thing before it appears |
|---|---|
| `*` | any number of times, also never |
| `+` | at least once |
| `?` | once or never |
| `{4}`, `{2,4}` | four times, two to four times |

For `+`, `?`, `{ }`, `|` and `( )`, call `grep -E` or `sed -E`. Without `-E`, those characters are
ordinary ones.

```run
grep -E '^[0-9]{4} ' orders.txt
grep -E 'lamps? +(open|shipped)' orders.txt
```

```output
1041 lamp   shipped
1042 clamp  open
1043 lamps  open
1041 lamp   shipped
1042 clamp  open
1043 lamps  open
```

Read the second one aloud: `lamp`, perhaps an `s`, one or more spaces, then `open` or `shipped`.

Together, `.` and `*` make `.*`: any character, any number of times. That's what the wildcard `*`
means.

```run
grep '^104.*open' orders.txt
```

```output
1042 clamp  open
1043 lamps  open
```

## The classic mix-up

You want the names that end in `.log`, out of a list. The wildcard comes to mind first:

```run
ls | grep '*.log'
ls | grep '\.log$'
```

```output
app.log
shop.log
```

The first command prints nothing. To `grep`, a star at the beginning has nothing to repeat, so it
stands for a real star. The second says it properly: a dot, `log`, end.

Another one: a dot matches anything, so `5.0` also finds `5x0` and `5:0`. When you look for plain
text with signs in it, switch the patterns off with `grep -F '5.0'`.

## The other way round

`find -name` takes a wildcard, not a regular expression. Quote it, or Bash replaces it before `find`
sees it:

```run
find . -name 'report-*.txt' | sort
```

```output
./report-05.txt
./report-06.txt
./report-12.txt
```

`find` also has `-regex`, which has to fit the whole path, with the `./` in front.

## In Bash itself: both

`[[ … ]]` knows the two languages, and the sign tells you which one:

```run
order="1041-lamp"
[[ $order == 104* ]] && echo "wildcard fits"
[[ $order =~ ^[0-9]+ ]] && echo "number: ${BASH_REMATCH[0]}"
```

```output
wildcard fits
number: 1041
```

`==` compares with a wildcard, over the whole value. `=~` looks for a regular expression, anywhere
in it. Don't quote the pattern in either: quotes make it plain text. [`case`](/syntax/case/) and
`${name%.*}` use wildcards.

## Try one out

The [tester for regular expressions](/regex/) marks what a pattern finds in a text, and says what each
part of it means. It reads patterns as `grep`, `sed` and Bash do. Many other testers on the web are made
for JavaScript or Python, which have signs of their own.

## A small collection

| Looking for | Regular expression, with `-E` |
|---|---|
| An empty line | `^$` |
| A line with only spaces, or empty | `^[[:space:]]*$` |
| A number | `[0-9]+` |
| A date such as 2026-03-01 | `[0-9]{4}-[0-9]{2}-[0-9]{2}` |
| An IPv4 address, roughly | `([0-9]{1,3}\.){3}[0-9]{1,3}` |
| Text between double quotes | `"[^"]*"` |
| A comment line | `^[[:space:]]*#` |

`[[:space:]]` means any white space, `[[:digit:]]` any digit, `[[:alpha:]]` any letter.

`\d` for a digit comes from other languages. GNU `grep` knows it only with `-P`, `sed` and `awk` don't
at all. `[0-9]` works everywhere.

## Usual mistakes

- **`grep *.log`** without quotes: Bash replaces the star with file names, and `grep` takes the
  first one as the pattern.
- **`".*"` for text between quotes** takes as much as it can, up to the last quote on the line.
  Write `"[^"]*"`: a quote, anything but quotes, a quote.
- **`[A-z]`** also contains `[`, `\`, `]`, `^`, `_` and `` ` ``. Write `[A-Za-z]`.
