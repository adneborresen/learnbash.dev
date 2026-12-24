---
id: longest-line
title: The longest line
kind: drill
level: Medium
topics: [text, awk]
check: answer
answer_label: Line number
expected_answer: "127"
---

## Task

`~/descriptions.txt` has one product description per line. On the website, one of them is too long
for its box. Which line is the **longest**, counted in characters?

Enter the number of that line. Line 1 is the first line of the file, and empty lines count too.

For example, in this file the answer would be `4`:

```
Bamboo tray, natural

Door mat
Wool blanket, pale blue, made in Portugal
```

## Hint 1

You need two things about each line: how long it is, and its number. `awk` knows both. With the two
next to each other, finding the largest is a familiar job.

## Hint 2

In `awk`, `length` is the number of characters in the current line and `NR` is its number. Print
both, sort the result by the first number, and look at the last line. Compare the lengths as numbers,
or 9 beats 10.

## Explanation

```sh
awk '{ print length, NR }' ~/descriptions.txt | sort -n | tail -n 1
```

This prints `102 127`: a line with 102 characters, and it is line 127. For every line, `awk` prints
its length and its number, `sort -n` orders them by length, and `tail -n 1` keeps the largest.

Three slips give another answer:

- **`sort` without `-n`** compares the lengths as text. Then `99` comes after `102`, because 9 comes
  after 1, and you get line 38.
- **Counting words.** Line 38 also has the most words, but they are short.
- **Numbering only some of the lines.** `nl` gives no number to empty lines, so it would call this
  one line 121. `NR` counts every line, like `cat -n` and `grep -n` do.

`awk` can do the whole job, without sorting anything. It remembers the longest line so far:

```sh
awk 'length > max { max = length; line = NR } END { print line }' ~/descriptions.txt
```

Another way uses the length on its own. `wc -L` prints the length of the longest line, and `grep`
finds a line with that many characters:

```sh
wc -L ~/descriptions.txt
grep -nE '^.{102}$' ~/descriptions.txt
```

When several lines are equally long, that last way shows all of them.
