---
title: How do I remove duplicate lines from a file?
description: Keep each line once with awk or sort -u, with or without changing the order, also when only one column counts.
category: Files and folders
keywords: [remove duplicates, unique lines, dedupe file, delete repeated lines, keep first occurrence, uniq without sort, duplicate rows]
related: [commands/uniq, commands/sort, commands/awk, howto/delete-lines, howto/count-how-often]
exercises: [unique-in-order, one-entry-each]
setup: |
  cat > newsletter.csv <<'EOF'
  olsen@mail.example;Oslo
  baker@mail.example;Leeds
  olsen@mail.example;Oslo
  ito@mail.example;Osaka
  baker@mail.example;York
  EOF
---

```run
awk '!seen[$0]++' newsletter.csv
```

```output
olsen@mail.example;Oslo
baker@mail.example;Leeds
ito@mail.example;Osaka
baker@mail.example;York
```

This prints each line the first time it occurs and keeps the order. `$0` is the whole line. `awk` counts in `seen` how
often it has had this line, and `!` makes it print only when the count was still 0.

If the order doesn't matter, `sort -u newsletter.csv` does the same and sorts the lines.

## Change the file itself

Write the result to a new file, look at it, and then put it in the place of the old one:

```run
awk '!seen[$0]++' newsletter.csv > newsletter.new
wc -l newsletter.csv newsletter.new
```

```output
  5 newsletter.csv
  4 newsletter.new
  9 total
```

The last step is `mv newsletter.new newsletter.csv`.

`sort` can do it in one step: `sort -u -o list.txt list.txt`. It reads everything before it writes.

## Only one column counts

`baker@mail.example` is still there twice, with two towns. `-F` names the separator, and `$1` is the first column:

```run
awk -F ';' '!seen[$1]++' newsletter.csv
```

```output
olsen@mail.example;Oslo
baker@mail.example;Leeds
ito@mail.example;Osaka
```

The first line of each address stays. To treat `Baker` and `baker` as the same, write `!seen[tolower($1)]++`.

## See which lines are repeated

```run
sort newsletter.csv | uniq -d
```

```output
olsen@mail.example;Oslo
```

`uniq -d` prints one of each repeated line, and nothing if there are none.

## Usual mistakes

- **`uniq` alone** only removes repeats that are directly below each other. Sort first, or use `awk` as above.
- **`awk … list.txt > list.txt`** leaves an empty file. The shell empties it before `awk` starts.
- **Two lines that look the same both stay.** One has a space at the end, or a `\r` from Windows. `cat -A FILE` shows
  it: a `$` marks the end of each line.
- **The header moves** with `sort -u`. `awk` leaves it at the top.
