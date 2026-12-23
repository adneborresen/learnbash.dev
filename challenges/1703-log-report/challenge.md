---
id: log-report
title: Log report
module: projects
concept: "Project: a report with options"
introduces: []
reuses: [getopts, "usage message", awk, awk arrays, "awk -v", END, "sort -k", head, printf, functions, "|", ">&2", exit, "[ ]", quoted variables]
check: state
edit: [log-report.sh]
other_ways:
  one-awk-program: "One `awk` program reads the log once and counts everything. Only the sorting is left to `sort`."
---

## Story

All parts of the web shop write into the same log: the search, the cart, the payment and so on. Every Monday,
Tendai scrolls through it to find out which part needs a repair first, and every Monday the loudest colleague
decides. He would like to have numbers instead.

## Goal

Write `~/log-report.sh`. It reads a log like `~/shop.log` and says which parts have the most errors:

```
$ ./log-report.sh shop.log
Errors: 59 of 424 lines
search              23  39.0%
payment             14  23.7%
cart                 9  15.3%
```

A line of the log has the day, the time, the level, the part of the shop, and a text:

```
2026-12-14 07:11:27 ERROR photos Can not read the picture
```

- **What is an error:** a line whose **level** is `ERROR`. The word can also be in the text of other lines.
- **The first line** of the report has the number of errors and the number of all lines.
- **Below it** is one line for each part: its name, 16 characters wide and on the left; the number of its
  errors, 5 characters wide and on the right; its share of all errors, 5 characters wide, rounded to one
  decimal, with a `%` behind it. There is one space between two columns.
- **The order:** most errors first. Parts with the same number are in alphabetical order.
- **How many:** three parts at most, or as many as the option `-n` says.
- **Which day:** with the option `-d`, only the lines of that day are looked at, in the whole report:

```
$ ./log-report.sh -d 2026-12-15 -n 2 shop.log
Errors: 19 of 141 lines
payment             11  57.9%
cart                 4  21.1%
```

Three things can be different from usual:

- **There are no errors:** the report is only its first line, for example `Errors: 0 of 45 lines`.
- **The file doesn't exist or can't be read:** a message with its name on the error output, and exit status 1.
- **The script is called the wrong way:** the line `Usage: ./log-report.sh [-d DAY] [-n NUMBER] FILE` on the error
  output, and exit status 2. That is so for an unknown option, for a number that isn't a whole number from 1 up,
  and if there isn't exactly one file.

In the last two cases, there is nothing on the normal output. The check uses logs of its own, with other parts,
days and numbers.

## Hint 1

Do the report first and the options last. Start with the lines you need, then count them for each part, then
sort, then cut the list off, then make it look nice. Build it up as one pipeline and look at the result after
every step. `~/shop.log` and the two examples tell you whether you are on the right track.

## Hint 2

- The level and the part are fields, so `awk` can ask for them. An array counts for each name.
- `sort` can take two keys: the second one decides when the first is equal.
- Every share needs the number of **all** errors, also of the parts that aren't shown. So find out that number
  before you print the first line.
- If the day is a variable with nothing in it, that can mean "every day".

## Hint 3

The end of the script could look like this, with `day` and `number` from the options:

```sh
chosen() {      # the lines of the day, or all lines
  awk -v day="$day" 'day == "" || $1 == day' < "$file"
}
lines=$(chosen | wc -l)
errors=…
echo "Errors: $errors of $lines lines"
chosen |
  awk '…' |                       # one line for each part: NUMBER PART
  sort -k 1,1nr -k 2 |
  head -n "$number" |
  awk -v errors="$errors" '{ printf "…\n", $2, $1, 100 * $1 / errors }'
```

A `%` in the format of `printf` is written `%%`. Then try a day without errors, `-n 100`, `-n two`, and a file
with a space in its name.

## Explanation

The report is a pipeline in which every stage does one thing, and you can read it from top to bottom:

| Stage | What comes out |
|---|---|
| `chosen` | the lines of the day, or all of them |
| `awk '… count[$4]++ …'` | `23 search`, one line for each part, in any order |
| `sort -k 1,1nr -k 2` | the same lines, most errors first |
| `head -n "$number"` | the first few of them |
| `awk '{ printf … }'` | the neat columns |

The first `awk` prints the number **before** the name. That makes it easy for `sort`, and the last stage turns the
columns round again.

**`sort -k 1,1nr -k 2`** has two keys. `1,1` is only field 1, and the letters behind it belong to this key alone:
`n` compares numbers, `r` puts the largest first. If two lines are equal there, `-k 2` decides, in normal
alphabetical order. With `sort -nr`, equal numbers would come in reverse alphabetical order, because the `r` counts
for the whole line.

Where such reports go wrong:

- **`grep ERROR`** finds the word anywhere in the line. A customer who searches for "ERROR 404" isn't an error of
  the search, and a parcel that is expected on the 15th isn't a line of the 15th. That's why the script asks for
  `$3` and `$1`.
- **The share of what is shown.** If you add up the errors after `head`, three parts always make 100%, and the
  report hides that there are more.
- **Dividing by zero.** On a good day there are no errors. Here no part comes through the pipeline then, so
  nothing is divided. A script that calculates `100 / errors` once for all parts has to ask first, or `awk`
  stops with `fatal: division by zero attempted`.
- **A message in the report.** If the file is missing, the complaint must not end up in the table that Tendai
  forwards to everybody.

`awk … < "$file"` is a little safer than `awk … "$file"`. `awk` takes a file name with an `=` in it, such as
`day=15.log`, for a variable.

If you want the report every Monday morning without asking for it, `cron` can run it. Then the whole path of the
log belongs into the command.
