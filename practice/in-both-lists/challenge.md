---
id: in-both-lists
title: In both lists
kind: drill
level: Easy
topics: [text, search]
check: state
---

## Task

Two lists of names, neither of them sorted:

- `~/newsletter.txt`: everyone who gets the shop's newsletter
- `~/orders.txt`: one line for each order in December, with the customer's name

Save the people who are in **both** lists to `~/both.txt`: each name once, one per line, in any
order. Both lists stay unchanged.

Only complete names count. If `Eva Lind` gets the newsletter and `Eva Lindqvist` has ordered
something, these are two people.

## Hint 1

There are two ways. One command compares two sorted lists and tells you what they have in common.
Another can search a file for many texts at once, and takes those texts from a second file.

## Hint 2

`comm -12 LIST1 LIST2` prints only the lines that both have. Both must be sorted, and `sort -u` also
takes care of the customers with several orders. `<(sort -u FILE)` stands for the sorted list,
without an extra file.

## Explanation

```sh
comm -12 <(sort -u ~/newsletter.txt) <(sort -u ~/orders.txt) > ~/both.txt
```

`comm` puts the lines of two sorted lists into three columns: only in the first, only in the second,
in both. `-12` hides the first two columns. It compares complete lines, so `Ann Lee` and `Joann Lee`
stay two people.

`grep` can do it without sorting, if you give it all three options:

```sh
grep -xFf ~/newsletter.txt ~/orders.txt | sort -u > ~/both.txt
```

`-f` takes the texts to search for from a file, one per line. The other two are easy to forget:

- `-x` (the whole line must match) keeps `Joann Lee` and `Sam Bergman` out. Without it something
  worse happens as well: the newsletter list has an empty line, and an empty text is found in every
  line. You would get all the orders.
- `-F` (fixed text) makes sure that no character in a name has a special meaning.

One popular shortcut is wrong here: `sort newsletter.txt orders.txt | uniq -d` prints every name that
occurs at least twice. Kofi Mensah has three orders and doesn't get the newsletter, but would be in
the result. It only works when nobody is in the same list twice.
