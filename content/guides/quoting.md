---
title: Quoting in Bash
description: When to use single quotes, double quotes, a backslash or no quotes at all, and how to put a quote inside a quote.
category: Understand the shell
keywords: [single vs double quotes, escape, apostrophe in string, quotes inside quotes, special characters, literal dollar sign]
related: [syntax/quoting, guides/symbols, syntax/word-splitting, guides/how-bash-reads-a-line, guides/filenames-with-spaces, syntax/ansi-c-quoting]
exercises: [names-with-spaces, keep-it-together, say-it-clearly]
setup: |
  printf 'desk lamp;30\nbookend;12\nlamp shade;18\n' > prices.txt
  touch 'summer sale.txt' stock.txt
---

Bash gives a meaning to many characters: a space separates words, `$` starts a variable, `*` stands
for file names, `;` and `|` separate commands. Quotes take that meaning away. There are three
strengths.

| Written | `$name` and `$(…)` | Spaces, `*`, `;`, `\|` | Use it for |
|---|---|---|---|
| `'single'` | stay as they are | stay as they are | Text that must not change: patterns, programs for `awk` and `sed` |
| `"double"` | are filled in | stay as they are | Text with a variable in it |
| none | are filled in, then split | do their work | Plain words, and `*` when you mean files |

If you only remember one rule: **put double quotes around everything with a `$` in it.**

## Single quotes: exactly this

Between single quotes nothing is special. What you see is what the command gets.

```run
echo 'The lamp costs $30; order it with `lamp*` & pay later.'
```

```output
The lamp costs $30; order it with `lamp*` & pay later.
```

They're right for patterns and small programs, because those are full of characters that Bash would
like to change:

```run
grep '^lamp' prices.txt
awk -F';' '$2 > 15 { print $1 }' prices.txt
```

```output
lamp shade;18
desk lamp
lamp shade
```

With double quotes, Bash would replace `$2` and `$1` by its own arguments, which are empty here, and
`awk` would get another program.

## Double quotes: with variables filled in

```run
item="desk lamp"
echo "One $item, ordered on a $(date -d 2026-03-02 +%A)"
```

```output
One desk lamp, ordered on a Monday
```

The value stays in one piece. That matters most for file names. Without the quotes, the command gets
two:

```run
file="summer sale.txt"
wc -l $file
wc -l "$file"
```

```output
wc: summer: No such file or directory
wc: sale.txt: No such file or directory
0 total
0 summer sale.txt
```

Inside double quotes, four characters still mean something: `$`, `` ` ``, `\` and `"` itself. Write
a backslash in front of them to get the character:

```run
echo "She said \"\$30\""
```

```output
She said "$30"
```

At the prompt, `!` is a fifth one: `"wow!wow"` looks for an earlier command (see [event not
found](/errors/event-not-found/)). In scripts it isn't special.

## A backslash: only the next character

```run
wc -l summer\ sale.txt
```

```output
0 summer sale.txt
```

Tab completion writes names this way. For more than one special character, quotes are easier to
read.

A backslash at the very end of a line is different: it joins the next line to this one. See [line
continuation](/syntax/line-continuation/).

## Quotes don't have to surround the whole word

Quotes only switch the special meaning off and on again. You can start and stop them in the middle
of a word:

```run
folder="."
ls "$folder"/*.txt
```

```output
 ./prices.txt   ./stock.txt  './summer sale.txt'
```

`$folder` is protected and `*` is not, so it still matches files. `"$folder/*.txt"` would look for a
file whose name contains a star.

## An apostrophe in single quotes

A single quote can't appear between single quotes, not even with a backslash. Choose one of these:

```run
echo "It's sold out"
echo 'It'\''s sold out'
echo $'It\'s sold out'
```

```output
It's sold out
It's sold out
It's sold out
```

The first is the best when there's no `$` in the text. The second closes the quotes, adds an escaped
apostrophe, and opens them again. The third is [`$'…'`](/syntax/ansi-c-quoting/), which also knows
`\n` for a new line and `\t` for a tab.

If you forget, Bash waits for the closing quote with a `>`. Press Ctrl+C and start again.

## A variable in the middle of single quotes

You want a shell variable in an `awk` or `sed` program. Don't break up the quotes: hand the value
over properly.

```run
limit=15
awk -F';' -v min="$limit" '$2 > min { print $1 }' prices.txt
```

```output
desk lamp
lamp shade
```

`sed` has no such option. Use double quotes, and be sure the value contains no `/`, `&` or `\`:

```run
new="floor lamp"
sed "s/desk lamp/$new/" prices.txt
```

```output
floor lamp;30
bookend;12
lamp shade;18
```

## Quotes in a value do nothing

Quotes work only where you type them. When they come out of a variable, they're ordinary characters:

```run
options='-n 1 "summer sale.txt"'
head $options
```

```output
head: cannot open '"summer' for reading: No such file or directory
head: cannot open 'sale.txt"' for reading: No such file or directory
```

Keep a list of words in an [array](/syntax/arrays/), one item for each word:

```run
options=(-l "summer sale.txt")
wc "${options[@]}"
```

```output
0 summer sale.txt
```

`"${options[@]}"`, with the quotes, becomes one word for each item. `"$@"` does the same with a
script's arguments.

## When not to quote

- **`*` and `?` that should match files**: `rm *.tmp`. In quotes they're just characters.
- **`~`**: `"~/notes"` is a folder with the name `~`. Write `~/"my notes"` or `"$HOME/my notes"`.
- **The pattern in `[[ $name == *.txt ]]`** and the regular expression after `=~`. In quotes they're
  compared as plain text.
- **Inside `(( … ))`**: numbers have no spaces.
- **After `=` in an assignment**: `copy=$file` is safe. `copy="$file"` is too, and saves thinking
  about it.

## Check what you wrote

`printf '%q\n'` shows a value the way you'd have to type it, which makes strange characters visible:

```run
printf '%q\n' "$file"
```

```output
summer\ sale.txt
```

For a whole script, [ShellCheck](/guides/test-your-scripts/) finds nearly every missing quote.
