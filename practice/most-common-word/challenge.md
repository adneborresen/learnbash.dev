---
id: most-common-word
title: The most common word
kind: drill
level: Medium
topics: [text, pipes]
check: answer
answer_label: Count and word
expected_answer: 18 kettle
---

## Task

`~/reviews.txt` has what customers wrote about their orders. Which word do they use most often, and
how often?

- Capital and small letters make no difference.
- Punctuation doesn't belong to a word. `Mug`, `MUG!` and `"mug,"` are three times the same word.
- Every word counts, also small ones like `of` and `in`.

Enter the count and the word, for example `7 mug`.

## Hint 1

You can already count how often each **line** occurs. So first turn the text into a list with one
word per line, all written the same way. Look at that list before you count it.

## Hint 2

`tr -cs 'A-Za-z' '\n'` replaces everything that isn't a letter by a new line, and `tr 'A-Z' 'a-z'`
makes all letters small. After that it is the usual ranking: `sort`, `uniq -c`, `sort -nr`.

## Explanation

```sh
tr -cs 'A-Za-z' '\n' < ~/reviews.txt | tr 'A-Z' 'a-z' | sort | uniq -c | sort -nr | head -n 1
```

The first `tr` does most of the work. `-c` (complement) means "everything that is **not** in this
set", so each space, comma and quote becomes the end of a line. `-s` (squeeze) turns several of them
in a row into one. Without `-s`, the winner is an empty line.

The second `tr` makes the capitals small. The rest is the ranking you know: bring equal lines
together, count them, put the largest count on top.

Each half of the preparation matters. This is who wins without it:

| Left out | First place |
|---|---|
| nothing | 18 kettle |
| the small letters | 13 the |
| removing the punctuation | 16 a |

In both cases the kettles are spread over several entries: `kettle`, `Kettle`, `KETTLE`, or `kettle,`
and `kettle.`. The commands don't complain, because to them these are simply different words.

With `tr -cs`, a word like `don't` becomes `don` and `t`. If you want to keep such words whole, delete
the punctuation first and split at the spaces:

```sh
tr -d '[:punct:]' < ~/reviews.txt | tr -s ' ' '\n' | tr 'A-Z' 'a-z' | sort | uniq -c | sort -nr | head -n 1
```
