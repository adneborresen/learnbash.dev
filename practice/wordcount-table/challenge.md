---
id: wordcount-table
title: Word statistics
kind: script
level: Medium
topics: [arrays, loops, text]
check: state
edit: [top-words.sh]
---

## Task

Which words does a text use most? Write `~/top-words.sh`, so that `./top-words.sh NUMBER FILE…`
prints the most common words of one or more files, with how often each occurs:

```sh
./top-words.sh 5 about-us.txt
```

```
13 the
7 and
6 tea
4 it
4 we
```

- NUMBER is how many words to print. If there are fewer, print them all.
- A **word** is an unbroken row of letters from A to Z. Capital and small letters are the same, and
  the output has small ones. So `Milk-tea, 2 cups` has the three words `milk`, `tea` and `cups`.
- The most common word comes first. Words that occur equally often are in alphabetical order.
- Several files are counted together. A word never goes on from the end of one file into the next.
- Without a file, the script reads its standard input: `./top-words.sh 5 < about-us.txt` prints the
  same.
- If NUMBER isn't a whole number from 1 up, or a file can't be read, there is a message on the error
  output and the exit status is 1.

How much space there is between the number and the word doesn't matter.

## Hint 1

Get one word per line first, all in small letters. From there on it is a list like any other: count
equal lines, rank them, take the first few. The files need some care: names can have spaces, and the
last line of a file doesn't always end with a newline.

## Hint 2

`grep -ohE '[A-Za-z]+'` prints every match on a line of its own, without file names, and reads
standard input if it isn't given any files. So `"$@"` does the right thing in both cases, once
`shift` has taken the number away. Then `tr`, `sort`, `uniq -c`, and `sort -k 1,1nr -k 2,2`. Check
the files beforehand, in a loop with `[ -r "$file" ]`.

## Explanation

After the checks, the script is one pipeline:

```sh
grep -ohE '[A-Za-z]+' -- "$@" |
  tr '[:upper:]' '[:lower:]' |
  sort | uniq -c | sort -k 1,1nr -k 2,2 | head -n "$number"
```

`grep -o` prints only the matches, each on its own line. `-h` leaves out the file names, which
`grep` adds as soon as it gets more than one file. With no files, `"$@"` is nothing at all, and
`grep` reads standard input. Most commands work that way, so scripts built from them can too, for
free.

Three things go wrong easily:

- **Joined words.** `cat a.txt b.txt | …` puts the files together byte for byte. If `a.txt` ends
  without a newline, its last word and the first word of `b.txt` become one.
- **The order of equals.** `sort -nr` reverses everything, including the alphabet. `-k 1,1nr -k 2,2`
  sorts the number downwards and the word upwards.
- **Errors in the middle.** The exit status of a pipeline is that of its last command. `head` is
  always happy, even if `grep` couldn't open a file. That's why the script looks at the files first.

The same in Bash itself, with an associative array as the tally:

```sh
declare -A count
while read -r word; do
  count[$word]=$((${count[$word]:-0} + 1))
done < <(grep -ohE '[A-Za-z]+' -- "$@" | tr '[:upper:]' '[:lower:]')
for word in "${!count[@]}"; do
  echo "${count[$word]} $word"
done | sort -k 1,1nr -k 2,2 | head -n "$number"
```

This is worth it if the script needs the numbers for something else. For a table, `uniq -c` is
shorter and faster.
