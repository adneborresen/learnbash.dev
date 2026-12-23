---
title: "String operations: `${#text}`, `${text/old/new}`"
description: "How to take a text apart in Bash without another program: length, substrings, prefixes, suffixes, replacing, capitals."
category: Variables and expansion
keywords: [string manipulation, substring, length of a string, file extension, remove extension, replace text in variable, uppercase, lowercase, trim whitespace, concatenate, substring of a variable, uppercase first letter]
related: [syntax/parameter-expansion, syntax/compare-strings, commands/basename, commands/sed, commands/tr]
exercises: [parts-of-a-path, replace-in-place, pieces-of-text, shout-or-whisper, count-by-extension, flatten-the-folders, lower-case-names, palindrome, spaces-to-dashes]
setup: |
  mkdir -p scans
  touch 'scans/invoice 7.jpeg' scans/invoice8.jpeg
---

## Remove the beginning or the end

`%` cuts from the end, `#` from the beginning. After the sign comes a pattern as for file names, where `*`
stands for anything.

```run
file=/srv/shop/photo.tar.gz
echo "${file##*/}"
echo "${file%/*}"
echo "${file%.gz}"
echo "${file%%.*}"
```

```output
photo.tar.gz
/srv/shop
/srv/shop/photo.tar
/srv/shop/photo
```

One sign removes the shortest match, two the longest. So `##*/` removes everything up to the last `/` and
leaves the file name; `%/*` removes the last `/` and what follows, and leaves the folder.

With this you can change endings. The loop only prints the commands, without their quotes. Remove `echo` to run
them:

```run
for f in scans/*.jpeg; do echo mv "$f" "${f%.jpeg}.jpg"; done
```

```output
mv scans/invoice 7.jpeg scans/invoice 7.jpg
mv scans/invoice8.jpeg scans/invoice8.jpg
```

## Replace

```run
title="lamp, desk lamp, floor lamp"
echo "${title/lamp/light}"
echo "${title//lamp/light}"
echo "${title// /_}"
```

```output
light, desk lamp, floor lamp
light, desk light, floor light
lamp,_desk_lamp,_floor_lamp
```

One slash replaces the first match, two replace all of them. Without a second part, the match is removed:
`${title//,}`. The search text is a pattern here too, so a real star is `\*`.

## Length and parts

```run
code=DE-1042-X
echo "${#code}"
echo "${code:0:2}"
echo "${code:3:4}"
echo "${code: -1}"
```

```output
9
DE
1042
X
```

`${code:3:4}` means: leave out 3 characters, then take 4. A negative start counts from the end and needs
a space before the minus.

## Capitals

```run
city=oslo
echo "${city^} ${city^^}"
```

```output
Oslo OSLO
```

`${city,,}` makes everything small. Bash 3.2 on a Mac doesn't have these. `tr '[:lower:]' '[:upper:]'` works everywhere.

## Join

There's no sign for it. Write the values next to each other, or add to the end with `+=`:

```run
first=Ada last=Holm
full="$first $last"
full+=" (Oslo)"
echo "$full"
```

```output
Ada Holm (Oslo)
```

## Remove spaces around a text

`read` takes the first line and drops the spaces at both ends:

```run
padded="   desk lamp  "
read -r trimmed <<< "$padded"
echo "[$trimmed]"
```

```output
[desk lamp]
```

## Does it contain…?

`[[ ]]` [compares](/syntax/compare-strings/) with a pattern on the right. The stars stay outside the quotes:

```run
address="ada@example.com"
if [[ $address == *"@"* ]]; then echo "looks like an e-mail address"; fi
```

```output
looks like an e-mail address
```

## Usual mistakes

- **`${s:-2}` instead of `${s: -2}`.** Without the space it's a
  [default value](/syntax/default-values/).
- **Expecting the variable to change.** The form only gives a changed copy. Write `file=${file%.gz}`.
- **`${name%.*}` on a name without a dot in a folder with one.** `/etc/cron.d/backup` becomes
  `/etc/cron`. Take the file name first with `##*/`.
- **`&` in the new text.** Since Bash 5.2 it stands for what was found, so `${t//and/&}` changes nothing. Put
  it in quotes: `${t//and/"&"}`.
- **Regular expressions.** `.` and `+` have no special meaning in these patterns. For those, use
  [`=~`](/syntax/regex-match/) or `sed`.
