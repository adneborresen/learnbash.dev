---
title: "sed: unknown option to `s'"
description: There is a slash too many in the sed command, usually from a path or a variable. Use another character to separate the parts.
category: Running commands
keywords: ["sed: -e expression #1, char: unknown option to `s'", "bad flag in substitute command", "sed replace path", "sed slash in replacement", "sed escape slash", "sed url", "unterminated `s' command", "sed variable with slash"]
related: [commands/sed, howto/variable-in-sed-or-awk, syntax/quoting, howto/change-a-setting-in-a-file, howto/replace-text-in-many-files]
exercises: [correct-the-label, find-the-setting]
setup: |
  printf 'name=shop\nfiles=/var/www/old\nurl=http://shop.test/\n' > shop.conf
---

## What it means

The command `s/OLD/NEW/` has three slashes. What follows the third one are options, such as `g` for "all of them".
If a part contains a slash itself, `sed` takes it for the end of that part, and what is left makes no sense:

```run
sed 's/old/srv/new/' shop.conf
```

```output
sed: -e expression #1, char 11: unknown option to `s'
```

`sed` read: replace `old` by `srv`, with the option `n`, which doesn't exist. `char 11` is the place where it gave up,
counted from the start of the command. A Mac says `bad flag in substitute command: 'n'`.

## Use another separator

Whatever character comes right after `s` separates the parts. Take one that isn't in your text:

```run
sed 's|/var/www/old|/srv/shop|' shop.conf
```

```output
name=shop
files=/srv/shop
url=http://shop.test/
```

`|`, `#` and `,` are the usual ones. In a web address, `|` is the safest, because `#` can be part of it.

You can also put a backslash in front of every slash. It works, but is hard to read:
`sed 's/\/var\/www\/old/\/srv\/shop/'`.

## The slash comes from a variable

This line worked for months, until somebody chose a path as the value:

```run
target=/srv/shop
sed "s/old/$target/" shop.conf
```

```output
sed: -e expression #1, char 8: unknown option to `s'
```

Bash puts the value in before `sed` sees anything, so `sed` gets `s/old//srv/shop/`. To see that for yourself, put `echo`
in front:

```run
echo "s/old/$target/"
sed "s|/var/www/old|$target|" shop.conf | grep files
```

```output
s/old//srv/shop/
files=/srv/shop
```

## A path as a search pattern

To choose lines, the pattern stands between slashes as well. Here a path gives another message, which has nothing to do
with your version of `sed`:

```run
folder=/var/www
sed "/$folder/d" shop.conf
```

```output
sed: -e expression #1, char 11: expected newer version of sed
```

A different separator needs a backslash in front of the first one in this place:

```run
sed "\|$folder|d" shop.conf
```

```output
name=shop
url=http://shop.test/
```

## When the value can contain anything

The new separator only moves the problem: a value with `|` breaks it again. `&` and `\` don't cause a message, but a
wrong result, because they have a meaning in the new text. Put a backslash in front of all three first:

```run
target='/srv/shop|lamps & more'
safe=$(printf '%s\n' "$target" | sed 's/[&|\]/\\&/g')
sed "s|/var/www/old|$safe|" shop.conf | grep files
```

```output
files=/srv/shop|lamps & more
```

In a Bash script, you can also do without `sed`: `${line//"$old"/"$new"}` takes both as plain text. [How do I use a
variable in sed or awk?](/howto/variable-in-sed-or-awk/) has more about this.

## Other messages about the same command

| Message | What is wrong |
|---|---|
| ``unknown option to `s'``, but no slash too many | A wrong letter at the end, such as `s/a/b/G`, or two commands without `;` between them |
| ``unterminated `s' command`` | The last separator is missing, the value contains a line break, or there are no quotes and a space ended the command |
| ``unknown command: `S'`` | The first letter isn't a command of `sed`. Capital letters count |
| `can't read s/a/b/: No such file or directory` | A second command. Join both with `;`, or put `-e` in front of each |

A Mac says `invalid command code` when `-i` has no argument. There, write `sed -i '' 's|old|new|' FILE`.

## Usual mistakes

- **Trying it with `-i` first.** With a wrong separator, only a message appears. With a wrong pattern, the file is
  changed. Run it without `-i`, look, then add `-i`.
- **Single quotes around a variable.** In `'s|old|$target|'`, Bash doesn't replace `$target`, and `sed` writes the name
  of the variable.
