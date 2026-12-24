---
id: backup-with-date
title: Copy with a date
kind: script
level: Easy
topics: [files, robust scripts]
check: state
edit: [keep]
---

## Task

Before you change an important file, you want a copy of how it was. Write `~/keep`, which makes one
with today's date at the end of its name:

```sh
./keep prices.txt
```

If today is 24 December 2026, there is now a second file, `prices.txt.2026-12-24`, with the same
contents, and the script has printed its name:

```
prices.txt.2026-12-24
```

- The original stays as it is.
- The copy goes into the folder of the original: `./keep "plans/winter sale.txt"` makes
  `plans/winter sale.txt.2026-12-24` and prints exactly that.
- **It never overwrites anything.** If today's copy is already there, the script leaves it alone,
  says so on the error output, prints nothing on the normal output and ends with exit status 1.
- If the file doesn't exist, or no name is given, it does the same: a message on the error output,
  exit status 1, and no new file.

## Hint 1

Work out the name of the copy first and put it into a variable. Then there are two questions to ask
before anything is copied. Is there something to copy? Is the place still free?

## Hint 2

`date +%F` prints today's date in the form `2026-12-24`, so `copy=$1.$(date +%F)` is the new name,
with the folder still in front. `[ -f "$1" ]` and `[ -e "$copy" ]` answer the two questions. Put
every name in double quotes.

## Explanation

```sh
copy=$1.$(date +%F)
if [ ! -f "$1" ]; then
  echo "No such file: $1" >&2
  exit 1
elif [ -e "$copy" ]; then
  echo "Already there: $copy" >&2
  exit 1
fi
cp -- "$1" "$copy" && echo "$copy"
```

The date goes at the end, so the folder in front of the name needs no attention:
`plans/winter sale.txt` plus `.2026-12-24` is still in `plans`. With the date in front,
`2026-12-24-plans/winter sale.txt` would belong in a folder that doesn't exist.

Year, month, day is the best order for dates in file names. Sorted by name, the copies are also
sorted by age.

The important line is the one that does nothing. `cp` overwrites without asking, so the second
`./keep` of the day would replace the good copy of this morning with the version you broke at
lunchtime. That is exactly the file you wanted to keep.

The `&&` means that the name is only printed if the copy was really made. If `cp` fails, for example
because the disk is full, the script ends with the status of `cp`, because `cp && echo` was the last
thing it did.

Another way lets Bash do the check. After `set -o noclobber`, `>` refuses to overwrite an existing
file:

```sh
set -o noclobber
cat -- "$1" > "$copy" && echo "$copy"
```

The question whether the original exists is still yours. Otherwise `>` creates an empty copy before
`cat` finds out that there is nothing to read.
