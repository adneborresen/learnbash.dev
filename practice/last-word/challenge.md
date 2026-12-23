---
id: last-word
title: The last word
kind: drill
level: Easy
topics: [text, awk]
check: state
---

## Task

Everyone who packs a parcel writes a line into `~/packed.txt`, each in their own way. Only one thing
is always the same: the **last word** is the name of the person.

```
20398 one box, packed by Teodora
20399 gift Sam
```

Save the names to `~/packers.txt`: one per line, one for every line of `~/packed.txt`, in the same
order. Repeated names stay. For these two lines, the result would be:

```
Teodora
Sam
```

## Hint 1

The name is the third word on one line and the sixth on another, so counting from the left doesn't
help. Some lines also end in spaces that you can't see. Which tool splits a line into words and knows
how many there are?

## Hint 2

In `awk`, `NF` is the number of words on the line, and `$NF` is the word with that number: the last
one.

## Explanation

```sh
awk '{ print $NF }' ~/packed.txt > ~/packers.txt
```

`awk` splits every line into words, `$1`, `$2` and so on. `NF` (number of fields) says how many there
are. On a line with six words `NF` is 6, so `$NF` means `$6`; on a line with a single word it means
`$1`. The dollar sign makes the difference: `print NF` prints the number 6, not the word.

`awk` takes any number of spaces as one separator and ignores those at the start and the end of the
line. Other ways stumble over exactly that. This one deletes everything up to the last space:

```sh
sed 's/.* //' ~/packed.txt
```

It works until a line ends in a space. Then nothing is left after the last space, and you get an
empty line. Remove the spaces at the end first, and it is right again:

```sh
sed -e 's/ *$//' -e 's/.* //' ~/packed.txt > ~/packers.txt
```

Letters aren't enough to describe a name, either. `grep -oE '[A-Za-z]+$'` turns `Jean-Luc` into `Luc`.

`$(NF-1)` is the last word but one.
