---
title: How do I split a text at a comma?
description: Cut a Bash string into parts at a comma or any other separator, and get them as a list.
category: Text and variables
keywords: [split string, string to array, delimiter, separator, comma separated, explode, tokenize, IFS read, split by character, cut string]
related: [commands/read, syntax/arrays, syntax/word-splitting, howto/join-a-list, guides/read-csv-and-json]
exercises: [split-the-record, csv-column]
---

```sh
IFS=, read -r -a parts <<< "$text"
```

`read -a` puts the pieces into a list (an [array](/syntax/arrays/)). `IFS` holds the characters at which it cuts.
In front of `read`, on the same line, the change only counts for this one command.

```run
text="lamp,desk lamp,rug"
IFS=, read -r -a parts <<< "$text"
echo "${#parts[@]} parts, the first is: ${parts[0]}"
for part in "${parts[@]}"; do echo "- $part"; done
```

```output
3 parts, the first is: lamp
- lamp
- desk lamp
- rug
```

For another character, change `IFS`: `IFS=:` or `IFS=';'`, with quotes because `;` means something to the shell.

## Each part has a name

If you know how many parts there are, name the variables instead of `-a parts`:

```run
IFS=, read -r product size price <<< "desk,120x80,180"
echo "$product: $price"
```

```output
desk: 180
```

## Only the first or the last part

```run
echo "${text%%,*}"
echo "${text##*,}"
echo "${text#*,}"
```

```output
lamp
rug
desk lamp,rug
```

The last one is everything after the first comma.

## A separator of several characters

With `IFS=,` the space after a comma stays in front of the next part. `IFS=', '` doesn't help: every character in
`IFS` is a separator of its own, so it would also cut `desk lamp`. Turn the separator into line breaks instead, and
read the lines with [`mapfile`](/commands/mapfile/) (Bash 4 or newer):

```run
text="lamp, desk lamp, rug"
mapfile -t parts <<< "${text//, /$'\n'}"
printf '[%s]\n' "${parts[@]}"
```

```output
[lamp]
[desk lamp]
[rug]
```

## Usual mistakes

- **`IFS=,` on a line of its own** changes how the whole rest of the script cuts texts. Keep it in front of `read`.
- **`parts=($text)`** cuts at spaces as long as `IFS` is unchanged, and replaces a `*` in the text with the names of
  files.
- **`echo "$text" | read -r -a parts`** leaves the list empty, because `read` runs in a copy of the shell there.
- **An empty part at the end is lost**: `a,b,` gives two parts. Empty ones in the middle stay, but not with tabs or spaces
  as the separator: several in a row count as one.
- **Only the first line is split.** For a file, put `read` into a [loop](/syntax/read-lines/).
- **CSV with quotes**, such as `"lamp, small",25`, needs a program that
  [understands it](/guides/read-csv-and-json/).
