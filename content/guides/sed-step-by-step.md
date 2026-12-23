---
title: sed, step by step
description: "Learn sed on one small file: print, pick lines, delete, replace, groups, several commands, editing in place, and a script in a file of its own."
category: Understand the shell
keywords: [sed tutorial, learn sed, sed for beginners, sed examples, sed script, sed address, sed range, sed groups, sed multiple commands, sed -n p, sed hold space, sed -f]
related: [commands/sed, guides/regular-expressions, guides/awk-step-by-step, guides/which-text-tool, guides/wildcards-and-regular-expressions, howto/variable-in-sed-or-awk]
exercises: [correct-the-label, only-some-lines, rearrange, edit-the-file-itself]
setup: |
  cat > prices.txt <<'XSETUPX'
  # price list, 2026-03-01
  # photos: /srv/old/photos

  [lamps]
  desk lamp   25 EUR
  floor lamp  89 EUR (was 99 EUR)

  [desks]
  oak desk    240 EUR
  small desk  120 EUR
  XSETUPX
---

`sed` reads a file line by line, does with each line what you say, and prints it. The [sed page](/commands/sed/) is for
looking things up. This guide starts at the beginning and ends with a small program, always on the same file: the price
list of a shop.

```run
cat prices.txt
```

```output
# price list, 2026-03-01
# photos: /srv/old/photos

[lamps]
desk lamp   25 EUR
floor lamp  89 EUR (was 99 EUR)

[desks]
oak desk    240 EUR
small desk  120 EUR
```

## 1. Print a line

The command `p` prints a line, and the number in front of it says which one:

```run
sed '5p' prices.txt | head -n 7
```

```output
# price list, 2026-03-01
# photos: /srv/old/photos

[lamps]
desk lamp   25 EUR
desk lamp   25 EUR
floor lamp  89 EUR (was 99 EUR)
```

Line 5 is there twice. This shows how `sed` works, for every line in turn:

1. It reads the line.
2. It does the commands that apply to it.
3. It prints what the line looks like now, whether you asked for it or not.

`-n` switches off the third step. Then only `p` prints:

```run
sed -n '5p' prices.txt
```

```output
desk lamp   25 EUR
```

The text in single quotes is the script. The quotes keep the shell away from it. The file itself stays as it is, until
step 9.

## 2. Say which lines

What stands in front of a command is its address. It can be a number, `$` for the last line, or a pattern between
slashes:

```run
sed -n '$p' prices.txt
sed -n '/lamp/p' prices.txt
```

```output
small desk  120 EUR
[lamps]
desk lamp   25 EUR
floor lamp  89 EUR (was 99 EUR)
```

The pattern is a [regular expression](/guides/wildcards-and-regular-expressions/), as in `grep`. Two addresses with a comma
are a range, from the first to the second. Here from the line that starts with `[desks` to the end:

```run
sed -n '/^\[desks/,$p' prices.txt
```

```output
[desks]
oak desk    240 EUR
small desk  120 EUR
```

The backslash is there because `[` means something in a pattern. A `!` after the address turns it round: all lines
except these.

```run
sed -n '/EUR/!p' prices.txt
```

```output
# price list, 2026-03-01
# photos: /srv/old/photos

[lamps]

[desks]
```

| Address | Lines |
|---|---|
| `5` | line 5 |
| `$` | the last one |
| `4,6` | 4 to 6 |
| `/EUR/` | those with `EUR` |
| `/^\[lamps/,/^$/` | from the heading to the next empty line |
| `8,+2` | line 8 and the two after it (on a Mac from macOS 11 on) |
| `/EUR/!` | those without `EUR` |
| none | all |

A range starts again when the first pattern matches again further down, and runs to the end of the file if the second one
never comes. `sed` looks for the second pattern only from the next line on.

## 3. Delete lines

An address works in front of every command. `d` deletes the line, and `sed` goes on to the next one:

```run
sed '/^#/d' prices.txt | head -n 4
```

```output

[lamps]
desk lamp   25 EUR
floor lamp  89 EUR (was 99 EUR)
```

No `-n` here: you want to see the lines that are left.

## 4. Replace text

`s/old/new/` replaces. Without an address, it looks at every line:

```run
sed 's/EUR/euros/' prices.txt | tail -n 5
sed 's/EUR/euros/g' prices.txt | sed -n '6p'
```

```output
floor lamp  89 euros (was 99 EUR)

[desks]
oak desk    240 euros
small desk  120 euros
floor lamp  89 euros (was 99 euros)
```

`s` replaces the first match in **each line**, so the old price of the floor lamp stayed as it was. What comes after the
last slash changes that:

| At the end | Means |
|---|---|
| `g` | all matches in the line |
| `2` | only the second one |
| `I` | upper and lower case are the same (on a Mac from macOS 11 on) |
| `p` | print the line if something was replaced |

They can be combined. `-n` and `p` together show only the lines that have changed. That's the quickest way to check a
replacement:

```run
sed -n 's/EUR/euros/2p' prices.txt
sed -n 's/DESK/table/Ip' prices.txt
```

```output
floor lamp  89 EUR (was 99 euros)
table lamp   25 EUR
[tables]
oak table    240 EUR
small table  120 EUR
```

A table lamp wasn't the plan. With a range, only the desks become tables:

```run
sed -n '/^\[desks/,$s/desk/table/p' prices.txt
```

```output
[tables]
oak table    240 EUR
small table  120 EUR
```

## 5. When there are slashes in the text

After `s`, almost any character can be the separator. Take one that isn't in the text, such as `|`:

```run
sed -n 's|/srv/old|/srv/shop|p' prices.txt
```

```output
# photos: /srv/shop/photos
```

With slashes, it would have to be `s/\/srv\/old/\/srv\/shop/`. In an address, the first separator needs a backslash:
`\|/srv|d` deletes all lines with `/srv`.

## 6. Use what was found

You often know what the text looks like, but not what it is. In the new text, `&` stands for whatever was found:

```run
sed -n -E 's|[0-9]+ EUR|<b>&</b>|p' prices.txt
```

```output
desk lamp   <b>25 EUR</b>
floor lamp  <b>89 EUR</b> (was 99 EUR)
oak desk    <b>240 EUR</b>
small desk  <b>120 EUR</b>
```

If the new text has a real `&` in it, write `\&`: `s/desk/desk \& chair/`.

`[0-9]+` means "one or more digits". With `-E`, the characters `+ ? | ( ) { }` have their special meaning. Without it,
they're ordinary characters.

Parentheses remember a part of the match. `\1` is what the first pair found, `\2` the second. So you can leave parts out and
put the others in a new order:

```run
sed -n -E 's/^(.*[^ ]) +([0-9]+) EUR$/\2 euros: \1/p' prices.txt
```

```output
25 euros: desk lamp
240 euros: oak desk
120 euros: small desk
```

Read the pattern from the left: the start of the line; anything that doesn't end in a space, which is the name; some spaces; a
number; `EUR` and the end of the line. The floor lamp has something after its price, so the pattern doesn't fit, and `sed`
leaves it alone.

The first try is often `^(.*) +`, without the `[^ ]`. It works, but `.*` takes as much as it can, so all spaces but one end up
in the name.

## 7. Several commands

Write them one after another with `;` in between. Every line goes through all of them, from left to right:

```run
sed '/^#/d; /^$/d; s/ (was.*//' prices.txt
```

```output
[lamps]
desk lamp   25 EUR
floor lamp  89 EUR
[desks]
oak desk    240 EUR
small desk  120 EUR
```

`-e` does the same: `sed -e '/^#/d' -e '/^$/d' prices.txt`.

Each command gets the line as the one before left it. So the order matters. The small desk goes from 120 to 240, the oak one
from 240 to 260:

```run
sed -n 's/120/240/; s/240/260/; $p' prices.txt
sed -n 's/240/260/; s/120/240/; $p' prices.txt
```

```output
small desk  260 EUR
small desk  240 EUR
```

In the first version, the second command changes what the first one has just written.

Braces put several commands behind one address:

```run
sed -n '/^\[/{ s/^\[/== /; s/\]$/ ==/; p; }' prices.txt
```

```output
== lamps ==
== desks ==
```

## 8. Add and swap

`a` adds a line after, `i` puts one before, and `c` puts another in its place:

```run
sed '/^oak/a pine desk   180 EUR' prices.txt | tail -n 3
sed '/^oak/i pine desk   180 EUR' prices.txt | tail -n 3
sed '1c # price list, 2026-04-01' prices.txt | head -n 2
```

```output
oak desk    240 EUR
pine desk   180 EUR
small desk  120 EUR
pine desk   180 EUR
oak desk    240 EUR
small desk  120 EUR
# price list, 2026-04-01
# photos: /srv/old/photos
```

All that follows on the line is the new text, also a `;`. If another command comes after it, give each its own `-e`. For
spaces at the beginning, and for the way a Mac wants it, see
[How do I insert a line after another](/howto/insert-a-line-after-another/).

`y` swaps single characters: the first of the first list for the first of the second, and so on. Both lists must have the same
length.

```run
sed -n '/^\[/{ y/[]/()/; p; }' prices.txt
```

```output
(lamps)
(desks)
```

It does them all at once, so nothing is changed twice: `y/;,/,./` turns `lamp;24,90` into `lamp,24.90`. Unlike
[`tr`](/commands/tr/), `y` has no ranges: `y/a-z/A-Z/` changes only the letters `a` and `z`.

## 9. Change the file

Up to now, nothing has happened to `prices.txt`. Once the output is right, add `-i.bak`. The result then goes into the file
instead of onto the screen, and the old version stays, with `.bak` at the end of its name:

```run
sed -i.bak '1s/03-01/04-01/; s/ (was.*//' prices.txt
diff prices.txt.bak prices.txt
```

```output
1c1
< # price list, 2026-03-01
---
> # price list, 2026-04-01
6c6
< floor lamp  89 EUR (was 99 EUR)
---
> floor lamp  89 EUR
```

If that's not what you wanted, take the copy back:

```run
mv prices.txt.bak prices.txt
head -n 1 prices.txt
```

```output
# price list, 2026-03-01
```

Do it before the next `-i.bak`. That one overwrites the copy, and then the first version is gone.

**Take out `-n` before you add `-i`.** The file gets exactly what would have been on the screen. After
`sed -n -i.bak 's/EUR/euros/p'`, only the lines that have changed are left in it.

`-i` alone keeps no copy. On a Mac, it doesn't work without an ending: there, `sed -i '' '…' FILE` means "no copy". With
`-i.bak`, the same line works on [both systems](/guides/linux-and-macos/).

## 10. A script in a file

When the script gets longer, give it a file. There, each command has a line of its own, `#` starts a comment, and no quotes
are needed:

```run
cat > to-html.sed <<'EOF'
# Turns the price list into HTML.
# Usage: sed -E -f to-html.sed prices.txt

# Comments and empty lines aren't for customers.
/^#/d
/^$/d

# [lamps] becomes a heading.
s|^\[(.*)\]$|<h2>\1</h2>|

# An old price is crossed out.
s|\(was (.*)\)|<s>\1</s>|

# The name, spaces, the price, and perhaps the old one.
s|^(.*[^ ]) +([0-9]+ EUR)(.*)|<p>\1: <b>\2</b>\3</p>|
EOF
sed -E -f to-html.sed prices.txt
```

```output
<h2>lamps</h2>
<p>desk lamp: <b>25 EUR</b></p>
<p>floor lamp: <b>89 EUR</b> <s>99 EUR</s></p>
<h2>desks</h2>
<p>oak desk: <b>240 EUR</b></p>
<p>small desk: <b>120 EUR</b></p>
```

- `\(` and `\)` are real parentheses here, because with `-E` the plain ones make a group.
- The order matters here too. If the last two commands changed places, `.*` would go up to the last price in the line, and the
  name would be `floor lamp  89 EUR (was`.
- The script only works with `-E`. A comment at the top that says how to call it saves you the search.

Build such a file one command at a time, and look at the output after each.

## 11. More than one line

`sed` sees one line at a time. `N` fetches the next one and adds it, with a line break between them, which a pattern can
then find as `\n`. This puts the first item next to its heading:

```run
sed '/^\[/{ N; s/\n/ /; }' prices.txt | tail -n 2
```

```output
[desks] oak desk    240 EUR
small desk  120 EUR
```

Now the heading in front of **every** item. For that, `sed` has to remember something from an earlier line. It has a second
memory, called the hold space: `h` copies the line into it, `G` adds its contents to the line.

```run
sed -n -E '/^\[/h; /EUR/{ G; s/(.*)\n(.*)/\2 \1/p; }' prices.txt
```

```output
[lamps] desk lamp   25 EUR
[lamps] floor lamp  89 EUR (was 99 EUR)
[desks] oak desk    240 EUR
[desks] small desk  120 EUR
```

It works, and next month nobody will know why. In `awk`, a memory is a variable with a name:

```run
awk '/^\[/ { part = $0 }  /EUR/ { print part, $0 }' prices.txt
```

```output
[lamps] desk lamp   25 EUR
[lamps] floor lamp  89 EUR (was 99 EUR)
[desks] oak desk    240 EUR
[desks] small desk  120 EUR
```

So this is a good place to stop with `sed`. You'll meet such lines on the web, and there's often a command that does the
same:

| On the web | What it does | Shorter |
|---|---|---|
| `sed -n '1!G;h;$p' FILE` | prints the lines from last to first | [`tac FILE`](/commands/tac/) |
| `sed ':a;N;$!ba;s/\n/ /g' FILE` | joins all lines to one | [`paste -sd ' ' FILE`](/commands/paste/) |

When you need the second memory yourself, go on with [awk, step by step](/guides/awk-step-by-step/).

## When something else is better

- **Find lines:** [`grep`](/commands/grep/). It also says with its exit status whether there were any.
- **Columns, numbers, comparisons:** [`awk`](/guides/awk-step-by-step/). `sed` can't calculate.
- **Text in a variable:** Bash does it itself with [`${text/old/new}`](/syntax/string-operations/).
- **A value from a variable:** possible, but [with care](/howto/variable-in-sed-or-awk/).
- **JSON or a whole web page:** a line isn't a unit there. Use [`jq`](/commands/jq/) for JSON.

## If it doesn't do what you expect

`sed` doesn't say when a pattern isn't found. If nothing has changed, test the address alone: `sed -n '/^oak/p' prices.txt`.
If that prints nothing, look at the line with the command `l`, which shows what's invisible:

```run
printf 'oak\tdesk \r\n' | sed -n 'l'
```

```output
oak\tdesk \r$
```

There's a tab, a space at the end, and `\r`, a [Windows line ending](/howto/windows-line-endings/). `$` marks the end of the line.

- **Every line is there twice.** There's a `p` without `-n`.
- **Too much has changed.** `.*` takes as much as it can. Say what may come instead: `[^)]*` is anything up to the next `)`.
- **An error with `char 9`.** That's how far `sed` got in the script. With `-f`, it names the line instead. Often a separator is
  missing, or [the text contains one](/errors/sed-unknown-option/).
- **``unmatched `{'``**: the closing brace is missing.
- **`extra characters at the end of p command`** on a Mac: there must be a `;` in front of the closing brace, as in all
  examples here.
- **``invalid reference \1 on `s' command's RHS``**: there's no group in the pattern. Without `-E`, `( )` are ordinary
  characters.
