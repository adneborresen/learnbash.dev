---
id: compare-without-files
title: "Compare without extra files"
module: streams
concept: "The output of a command in place of a file"
introduces: ["<( )"]
reuses: [diff, sort, "~"]
check: answer
answer_label: "Article code"
expected_answer: "LM-404"
---

## Story

A customer has ordered a lamp from the website, and the warehouse has never heard of it. Ravi wants
to know which article it is.

He has two lists: `~/website.txt` in the order customers like the articles, and `~/warehouse.txt` in
the order of the shelves. Both have 42 lines.

## Goal

Find the one article that is on the website but **not** in the warehouse, and enter its code, for
example `BT-201`. (There is also one the other way round. Ravi doesn't mind that one.)

The home folder is copied to every other server each hour, so keep it tidy: both lists stay as they
are, and no other file is left there when you have finished.

Start with `diff ~/website.txt ~/warehouse.txt`, and see why that doesn't help.

## Hint 1

`diff` goes through both lists from top to bottom, so it reports every article that is in another
place. If both lists were sorted, only the real differences would remain. But `diff` wants two files,
and you shouldn't save sorted copies.

## Hint 2

Bash can put the output of a command where a file name is expected: `<(COMMAND)`. You need it twice,
once for each list, each time with `sort` in the brackets. No space between `<` and `(`.

## Hint 3

Run `diff <(sort ~/website.txt) <(sort ~/warehouse.txt)`. The website was named first, so its extra
article is on the line that starts with `<`.

## Explanation

**`<(COMMAND)`** is called **process substitution**. Bash runs the command, connects its output to a
temporary name, and puts that name in its place. You can look at it:

```
$ echo <(sort ~/website.txt)
/dev/fd/63
```

So `diff` is started with two names, opens both like files, and reads two sorted lists. Nothing is
saved on the disk, and there is nothing to clean up. The number may be a different one.

Why not a pipe? A pipe leads into a command's one and only standard input. `diff` needs two inputs,
and `<( )` can appear as often as you like.

The same without it works too, but it takes four steps instead of one:

```sh
sort website.txt > a.txt
sort warehouse.txt > b.txt
diff a.txt b.txt
rm a.txt b.txt
```

The usual mistakes:

- **A space after `<`:** `diff <(sort a) < (sort b)` gives ``syntax error near unexpected token `('``.
  With the space, `<` is the ordinary arrow for a file.
- **Comparing unsorted lists:** here `diff` printed 66 lines, although only two articles are
  different.

`<( )` belongs to Bash and a few other shells. In a script that starts with `#!/bin/sh` it is an
error on many systems.
