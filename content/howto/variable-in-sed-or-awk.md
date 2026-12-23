---
title: How do I use a variable in sed or awk?
description: Put the value of a shell variable into a sed or awk command, also when it contains slashes or an ampersand.
category: Text and variables
keywords: [shell variable in sed, bash variable in awk, awk -v, sed double quotes, variable not expanded in sed, "unknown option to s", replace with variable, slash in sed]
related: [commands/sed, commands/awk, syntax/quoting, syntax/string-operations, howto/replace-text-in-many-files, howto/fill-in-a-template]
exercises: [pass-a-value, correct-the-label]
setup: |
  printf 'lamp 25\ndesk 140\nrug 75\n' > prices.txt
  printf 'Welcome to SHOP.\nFiles: /srv/old/files\n' > page.txt
---

```sh
sed "s/lamp/$name/" prices.txt
awk -v min="$min" '$2 >= min' prices.txt
```

- **`sed`**: put the command in double quotes. In single quotes, Bash leaves `$name` alone, and `sed` prints
  exactly these characters.
- **`awk`**: leave the program in single quotes, and hand the value over with `-v`. Inside, the name has no `$`,
  because `$2` means the second column there.

```run
name="desk lamp"
sed "s/lamp/$name/" prices.txt
min=70
awk -v min="$min" '$2 >= min { print $1 }' prices.txt
```

```output
desk lamp 25
desk 140
rug 75
desk
rug
```

## The value contains a slash

Then `sed` takes the slash for the end of the text, and says ``unknown option to `s'``. After `s`, you can use another
character as the separator:

```run
folder=/srv/shop/files
sed "s|/srv/old/files|$folder|" page.txt
```

```output
Welcome to SHOP.
Files: /srv/shop/files
```

## The value contains `&` or a backslash

In the new text, `&` means "what was found", and a backslash is special too. A backslash in front of these and of the
separator takes the meaning away:

```run
shop='Lamps & more'
safe=$(sed 's/[&|\]/\\&/g' <<< "$shop")
echo "$safe"
sed "s|SHOP|$safe|" page.txt
```

```output
Lamps \& more
Welcome to Lamps & more.
Files: /srv/old/files
```

The first `sed` puts a backslash in front of every `&`, `|` and `\` of the value.

## The value can be anything

A line break in the new text still stops `sed`. In the text to look for, other characters are special: `10.0.0.1` also
finds `10x0y0z1`, because a dot means any character. For a small file, let Bash do it. With both variables in quotes, no
character has a meaning of its own:

```run
old=SHOP
text=$(< page.txt)
echo "${text//"$old"/"$shop"}"
```

```output
Welcome to Lamps & more.
Files: /srv/old/files
```

The old Bash on a Mac also prints the quotes around `$shop`. Leave those two out there.

## A column or a search text for `awk`

```run
column=2
awk -v col="$column" '{ print $col }' prices.txt
word=lamp
awk -v word="$word" '$1 == word { print $2 }' prices.txt
```

```output
25
140
75
25
```

`$col` is the column whose number is in `col`. For a regular expression in a variable, write `$1 ~ word`.

## Usual mistakes

- **`awk "{ print $2 }"`** in double quotes: Bash replaces `$2` first, usually by nothing, and `awk` prints whole
  lines.
- **`sed 's/lamp/'$name'/'`** breaks at the first space in `$name`, with ``unterminated `s' command``. Use double quotes
  around everything.
- **`sed "$d" FILE`** should delete the last line, but Bash puts the variable `d` there. A `$` that belongs to `sed`
  needs single quotes or a backslash.
- **Backslashes with `awk -v`.** `C:\new` arrives with a line break, because `\n` is understood. Write
  `dir="$dir" awk '{ print ENVIRON["dir"] }'` instead.
- **Text from strangers** in a `sed` command. It becomes part of a program that can write files. Replace it with Bash,
  as above.
