---
id: middle-of-the-file
title: The middle of the file
kind: drill
level: Easy
topics: [text]
check: state
---

## Task

A monitoring page says that something went wrong between line 120 and line 140 of `~/server.log`.
Save exactly these lines to `~/excerpt.txt`, to send them to a colleague.

- Line 120 is the first line of the excerpt and line 140 the last.
- The lines stay as they are, in the same order. The empty lines between them count, and stay too.
- `~/server.log` doesn't change.

## Hint 1

You know how to print the beginning of a file, and how to print the end. The middle is the end of a
beginning. There is also a tool that prints lines by their numbers.

## Hint 2

`sed -n 'FIRST,LASTp' FILE` prints only the lines from number FIRST to number LAST. Send the output
to the new file, then count its lines: from 120 to 140 there are 21.

## Explanation

```sh
sed -n '120,140p' ~/server.log > ~/excerpt.txt
```

`120,140` says which lines, `p` prints them. `-n` stops `sed` from printing all the others, which it
normally does. Without `-n` you get the whole log, with these 21 lines twice.

Without `sed`, take the first 140 lines, and of those everything from line 120 on:

```sh
head -n 140 ~/server.log | tail -n +120 > ~/excerpt.txt
```

The usual mistake is a line too few. From 120 to 140 looks like 20 lines, but both ends belong to
it, so there are 140 - 120 + 1 = 21. `head -n 140 | tail -n 20` starts at line 121. The versions with
`120,140p` and `+120` don't need this sum, which is a good reason to prefer them.

`awk 'NR >= 120 && NR <= 140'` does the same, too. It is handy when the lines should also meet
another condition.
