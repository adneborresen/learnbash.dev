---
title: grep, cut, sed or awk? Choose the right text tool
description: "Which command for which job: find lines, take a column, replace text, add up numbers. With one small file and every tool applied to it."
category: Understand the shell
keywords: [grep vs awk, sed vs awk, cut vs awk, text processing, which tool, difference between grep sed awk, filter text, process log file]
related: [commands/grep, commands/sed, commands/awk, commands/cut, guides/wildcards-and-regular-expressions]
exercises: [how-many-errors, pick-a-field, find-and-replace, totals-per-name]
setup: |
  cat > orders.csv <<'END'
  date,customer,item,pieces,price
  2026-03-02,Amara,desk lamp,2,39.00
  2026-03-02,Jonas,bookend,1,12.50
  2026-03-03,Amara,tray,4,8.00
  2026-03-04,Mei,desk lamp,1,39.00
  END
---

Linux has a small tool for each kind of work with text. Most of them can do a bit of each other's work, and that
makes it hard to choose. This is the short answer:

| You want | Use | Why |
|---|---|---|
| Lines that contain something | [`grep`](/commands/grep/) | That's all it does, and it's fast |
| One column | [`cut`](/commands/cut/) | Short, when one fixed sign separates the columns |
| A column from output with many spaces | [`awk`](/commands/awk/) | Takes any number of spaces as one separator |
| Replace or delete text | [`sed`](/commands/sed/) | Edits line by line |
| Change single characters | [`tr`](/commands/tr/) | Upper case, line breaks, repeated spaces |
| Conditions on columns, sums, groups | [`awk`](/commands/awk/) | Knows columns, numbers and arrays |
| Put in order, count duplicates | [`sort`](/commands/sort/), [`uniq`](/commands/uniq/) | They compare lines with each other |
| JSON | [`jq`](/commands/jq/) | The others don't understand its structure |
| CSV with quoted fields | A CSV tool or Python | A comma inside quotes confuses all of the above |

The rest of this page does real work with one file, so that you see the differences:

```run
cat orders.csv
```

```output
date,customer,item,pieces,price
2026-03-02,Amara,desk lamp,2,39.00
2026-03-02,Jonas,bookend,1,12.50
2026-03-03,Amara,tray,4,8.00
2026-03-04,Mei,desk lamp,1,39.00
```

## Whole lines: grep

`grep` keeps or drops lines and never changes them.

```run
grep Amara orders.csv
grep -c 'desk lamp' orders.csv
```

```output
2026-03-02,Amara,desk lamp,2,39.00
2026-03-03,Amara,tray,4,8.00
2
```

It looks at the whole line and knows no columns. `grep Amara` would also find an item called "Amara vase". If
the place matters, that's work for `awk`.

## A column: cut or awk

```run
cut -d , -f 2,3 orders.csv | head -n 3
```

```output
customer,item
Amara,desk lamp
Jonas,bookend
```

`cut` needs exactly one separator between two columns. The output of `ls -l`, `ps` or `df` is lined up with many
spaces. There `awk` is the right tool:

```run
printf 'disk1     40G   12G\nhome     100G   71G\n' > disks.txt
awk '{ print $1, $3 }' disks.txt
```

```output
disk1 12G
home 71G
```

`awk` can also print the columns in another order. `cut` can't: `-f 3,2` prints column 2 first all the same.

## Change text: sed

```run
sed 's/desk lamp/table lamp/' orders.csv | tail -n 1
sed '1d' orders.csv | head -n 1
```

```output
2026-03-04,Mei,table lamp,1,39.00
2026-03-02,Amara,desk lamp,2,39.00
```

`s/OLD/NEW/` replaces, `1d` deletes line 1. With `-i`, `sed` changes the file itself; without it, only the output.

For a single replacement in a variable, no tool is needed: Bash does it with
[`${text/old/new}`](/syntax/string-operations/).

## Calculate and compare: awk

A condition on one column, and a calculation with two:

```run
awk -F , '$4 > 1 { print $3, $4 * $5 }' orders.csv
```

```output
item 0
desk lamp 78
tray 32
```

The first line of the output is wrong: `awk` compared the heading as text. `NR > 1` leaves out line 1. This is
the total for each customer:

```run
awk -F , 'NR > 1 { sum[$2] += $4 * $5 } END { for (name in sum) print name, sum[name] }' orders.csv | sort
```

```output
Amara 110
Jonas 12.5
Mei 39
```

No other tool in the table can do that in one line.

## Two tools or one?

People often combine what one tool does alone. It isn't wrong, only longer:

| Seen often | Shorter |
|---|---|
| `cat orders.csv \| grep Mei` | `grep Mei orders.csv` |
| `grep Mei orders.csv \| awk -F , '{ print $3 }'` | `awk -F , '/Mei/ { print $3 }' orders.csv` |
| `grep Mei orders.csv \| wc -l` | `grep -c Mei orders.csv` |
| `sort names.txt \| uniq` | `sort -u names.txt` |

At the prompt, take what comes to mind first: a chain of small steps is easy to build and to check, one step at
a time. In a script that somebody has to read next year, take the version whose purpose is easiest to see.

## When none of them fits

- **The structure goes over several lines**, as in JSON, XML or HTML. Tools that work line by line break as soon
  as somebody formats the file differently. Use `jq` for JSON and a real parser for the others.
- **The program gets longer than about ten lines.** `awk` can do it, but then a language such as Python is easier
  to read and test. See [Bash or Python](/guides/bash-or-python/).
