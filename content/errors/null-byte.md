---
title: "ignored null byte in input"
description: "A command inside $( ) printed a character that a variable can't hold. Bash left it out and warns you."
category: Scripts
keywords: ["warning: command substitution: ignored null byte in input", "null byte", "NUL character", "binary data in variable", "/proc cmdline", "find -print0 in variable"]
related: [syntax/command-substitution, commands/mapfile, commands/tr, commands/xargs, syntax/read-lines]
exercises: [awkward-names, a-careful-loop]
setup: |
  mkdir -p photos
  touch 'photos/desk lamp.jpg' photos/chair.jpg
  printf 'SHOP\0\0\1\0lamp\0' > stock.db
---

## What it means

```run
files=$(find photos -name '*.jpg' -print0)
```

```output
-bash: warning: command substitution: ignored null byte in input
```

A null byte is a character with the number 0. It isn't visible, and it isn't the digit `0`. A variable in Bash can't contain
one, so it was left out. This is a warning: the variable was set, but with something missing. Here all names are
glued together:

```run
find photos -name '*.jpg' -print0 | tr '\0' '\n' | wc -l
printf '%s\n' "$files" | wc -l
```

```output
2
1
```

Versions before 4.4 drop the null bytes without saying anything.

## Names separated by null bytes

`find -print0`, `grep -Z`, `sort -z` and others use the null byte between names, because it's the only character that no file name can contain. To
keep them apart, read them into an array:

```run
mapfile -d '' files < <(find photos -name '*.jpg' -print0 | sort -z)
echo "${#files[@]} files"
printf '%s\n' "${files[@]}"
```

```output
2 files
photos/chair.jpg
photos/desk lamp.jpg
```

Or pass them on directly, without a variable:

```run
find photos -name '*.jpg' -print0 | xargs -0 ls
```

```output
 photos/chair.jpg  'photos/desk lamp.jpg'
```

## Files of the system

Some files in `/proc` separate their entries this way, for example the command line of a process. Turn the null bytes into spaces or
new lines before they get into the variable:

```run
command_line=$(tr '\0' ' ' < /proc/self/cmdline)
echo "$command_line"
```

```output
tr \0 …
```

## Text from Windows

If every second character disappears, or the text begins with strange signs, the file is probably UTF-16, a
common format on Windows. Each ordinary letter in it has a null byte next to it. Convert it:

```sh
iconv -f UTF-16 -t UTF-8 export.txt > export-utf8.txt
```

## Real binary data

Images, archives, databases and keys can contain any byte. Don't store them in variables:

```run
data=$(cat stock.db)
wc -c < stock.db
echo "${#data}"
```

```output
-bash: warning: command substitution: ignored null byte in input
13
9
```

Four bytes are gone. Leave such data in files and pipes, which keep everything. If it has to be in a variable, encode it as text:

```run
data=$(base64 < stock.db)
printf '%s' "$data" | base64 -d | cmp - stock.db && echo "identical"
```

```output
identical
```

## Usual mistakes

- **Hiding the warning** with `2> /dev/null`. It doesn't bring the missing bytes back, and it has no effect on the
  message if it's inside the brackets, since the warning comes from Bash.
- **A random password** from `$(head -c 16 /dev/urandom)`. Some bytes are lost or can't be typed. Use
  `$(head -c 16 /dev/urandom | base64)`.
