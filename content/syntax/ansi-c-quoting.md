---
title: "Tabs and line breaks: `$'\\t'`, `$'\\n'`"
description: "In $'…', Bash turns backslash codes into the real characters: tab, line break, escape, or any Unicode character."
category: Variables and expansion
keywords: [newline in a string, tab character, escape sequences, new line variable, ANSI-C quoting, unicode character, colour codes]
related: [syntax/quoting, syntax/escape, commands/printf, commands/echo, syntax/here-document, guides/characters-and-bytes]
exercises: []
setup: |
  printf 'lamp\t24\tOslo\ndesk\t180\tRome\n' > stock.tsv
---

## A real tab, a real line break

In ordinary quotes, `\n` is a backslash and an `n`. With a dollar sign in front of single quotes, Bash makes
the character of it:

```run
echo 'one\ntwo'
echo $'one\ntwo'
```

```output
one\ntwo
one
two
```

This happens before the command starts, so it works with every command.

## Commands that want one character

Several tools need a separator of exactly one character. `$'\t'` is the tab:

```run
cut -d $'\t' -f 1,3 stock.tsv
sort -t $'\t' -k 2 -n -r stock.tsv | head -n 1
grep $'\tRome' stock.tsv
```

```output
lamp	Oslo
desk	Rome
desk	180	Rome
desk	180	Rome
```

`cut` uses the tab anyway when you don't give `-d`; `sort` and `grep` need it. At the prompt the Tab key
completes names, so you can't type the character without pressing Ctrl+V first.

## Lines in a variable

```run
message=$'The shop is closed.\nWe open again on Monday.'
echo "$message"
```

```output
The shop is closed.
We open again on Monday.
```

Quote the variable when you print it. Without quotes the line break becomes a space.

`IFS=$'\n'` makes Bash split only at line breaks, not at spaces. For reading lines,
[`while read`](/syntax/read-lines/) is the better way.

## The codes

| Code | Character |
|---|---|
| `\n` | line break |
| `\t` | tab |
| `\r` | carriage return, the extra character at the end of Windows lines |
| `\e` | escape, for colours |
| `\'` | single quote |
| `\\` | backslash |
| `\101` | character with this octal number |
| `\x41` | character with this hexadecimal number |
| `\u20ac` | Unicode character with this number |

```run
echo $'It\'s \u20ac 24'
```

```output
It's € 24
```

This is also the only kind of single quotes in which a single quote can stand.

Colours in the terminal begin with `\e`:

```sh
red=$'\e[31m'
normal=$'\e[0m'
echo "${red}Backup failed${normal}"
```

## Or `printf`

`printf` understands the same codes in its format, and `$'…'` isn't needed there:

```run
printf 'item\tprice\nlamp\t24\n'
```

```output
item	price
lamp	24
```

## Usual mistakes

- **Variables inside.** `$'Hello $name\n'` prints `$name`, as in all single quotes. Put the parts next to each
  other: `"Hello $name"$'\n'`.
- **Double quotes: `$"\n"`.** That's a different thing, meant for translations, and gives `\n`.
- **`"\n"` in a variable.** `text="one\ntwo"` contains a backslash. Bash's `echo -e` would turn it into a line
  break, but other shells differ. Use `$'…'` when you set the variable.
- **In `sh`** it may not work. Many versions of `dash`, which is `sh` on Debian and Ubuntu, print the dollar
  sign.
