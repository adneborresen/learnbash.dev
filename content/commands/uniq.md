---
title: uniq
description: Removes, counts or shows repeated lines. It only compares neighbours, so the input is usually sorted first.
category: Working with text
keywords: [remove duplicates, duplicate lines, count occurrences, how often, distinct values]
usage: uniq [OPTION]... [INPUT [OUTPUT]]
options:
  - flags: ["-c", "--count"]
    text: Show in front of each line how many times it occurred in a row.
  - flags: ["-d", "--repeated"]
    text: Print only lines that are repeated, one of each.
  - flags: ["-D", "--all-repeated"]
    text: Print all repeated lines, every one of them.
  - flags: ["-u", "--unique"]
    text: Print only lines that are not repeated.
  - flags: ["-i", "--ignore-case"]
    text: Ignore the difference between upper and lower case.
  - flags: ["-f", "--skip-fields"]
    arg: N
    text: Don't compare the first N fields (separated by spaces).
  - flags: ["-s", "--skip-chars"]
    arg: N
    text: Don't compare the first N characters.
  - flags: ["-w", "--check-chars"]
    arg: N
    text: Compare only the first N characters.
  - flags: ["-z", "--zero-terminated"]
    text: Read and print entries that end in a null byte instead of lines.
related: [commands/sort, commands/comm, commands/awk, commands/wc, syntax/pipe]
exercises: [count-repeat-visits, top-visitor, one-entry-each, busiest-hour, most-common-word, same-content]
setup: |
  printf '%s\n' /lamp /lamp /desk /lamp /chair /desk > pages.txt
  cat > service.log <<'XSETUPX'
  08:01 shop started
  08:02 cannot reach payment
  08:03 cannot reach payment
  08:04 cannot reach payment
  08:09 payment is back
  XSETUPX
---

## Remove repeated lines

`uniq` compares each line with the one before it. Sort first, so that equal lines are neighbours:

```run
sort pages.txt | uniq
```

```output
/chair
/desk
/lamp
```

`sort -u pages.txt` does the same in one step. What `uniq` adds are the counts.

## Count how often each line occurs

```run
sort pages.txt | uniq -c
```

```output
      1 /chair
      2 /desk
      3 /lamp
```

A second `sort` puts the most frequent line first (`-n` by number, `-r` largest first):

```run
sort pages.txt | uniq -c | sort -rn | head -n 1
```

```output
      3 /lamp
```

Put `cut`, `awk` or `grep -o` in front to count one part of each line, such as the visitors in a web
server's log: `cut -d ' ' -f 1 access.log | sort | uniq -c | sort -rn | head`.

## Only the repeated lines, or only the others

`-d` shows what occurs more than once, `-u` what occurs exactly once:

```run
sort pages.txt | uniq -d
sort pages.txt | uniq -u
```

```output
/desk
/lamp
/chair
```

`sort list.txt | uniq -d` is a quick check for duplicates: no output means there are none.

## Without sorting

In a log the order matters, and repeats in a row are exactly what you want to shorten. `-f 1` leaves
the first field, the time, out of the comparison:

```run
uniq -c -f 1 service.log
```

```output
      1 08:01 shop started
      3 08:02 cannot reach payment
      1 08:09 payment is back
```

To remove **all** repeats and still keep the original order, use `awk`. It prints a line only when it
hasn't seen it before:

```run
awk '!seen[$0]++' pages.txt
```

```output
/lamp
/desk
/chair
```

## Usual mistakes

- **Duplicates are still there.** The input wasn't sorted, or the lines differ in something you can't
  see, such as a space at the end. `cat -A FILE` makes spaces and tabs visible.
- **`uniq a.txt b.txt` overwrites `b.txt`.** The second name is the file for the result, not another file
  to read. To read several files, write `sort a.txt b.txt | uniq`.
- **`uniq -u` to get each line once.** It drops every line that is repeated. For each line once, use
  `uniq` without options.
