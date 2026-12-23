---
id: is-it-intact
title: "Is it intact?"
module: storage
concept: "Checksums"
introduces: ["sha256sum"]
reuses: ["cd", "ls -l", "cat", ">"]
check: answer
answer_label: "Damaged file"
expected_answer: "books-2021.csv"
---

## Story

The tax office wants to see the shop's books of the last nine years. They have been on an old external
disk since January, and that disk makes strange noises now. Bilal has copied everything to `~/books`
while it still worked. There were no error messages, all files have the size they should have, and
nothing looks odd.

He isn't convinced. Luckily, somebody wrote down a checksum for each file in January, in the list
`~/books/SHA256SUMS`.

## Goal

One of the files in `~/books` is damaged. Enter its name.

A **checksum** is a long number, calculated from every byte of a file. Change one byte, and the number
is a completely different one. So a file that still has its checksum from January is still the same.

## Hint 1

Look at the list with `cat ~/books/SHA256SUMS`: a number and a name on each line. You could calculate the
numbers again and compare 64 digits by eye, nine times. The program that calculates them can also compare
them for you.

## Hint 2

`sha256sum FILE` prints the checksum of a file. With `-c` ("check") it reads a list like this one,
calculates every checksum again, and says for each file whether it still fits.

The list has the names without a folder. So go to the folder where the files are first.

## Hint 3

```sh
cd ~/books
sha256sum -c SHA256SUMS
```

Eight lines end in `OK`, one in `FAILED`. Enter the name on that one.

## Explanation

`sha256sum` turns the contents of any file into a number with 64 digits (0–9 and a–f). The same contents
always give the same number, on every computer. A single changed byte gives a completely different one:

```sh
echo "total 1184.50" | sha256sum     # 242bc6c1…
echo "total 1784.50" | sha256sum     # cb43ffff…
```

That's exactly what had happened here: one digit in one line of `books-2021.csv`. Neither the size nor the
date gave it away. The date of `books-2023.csv` is new, and the file is fine: somebody has only saved it
again. Dates and sizes are hints. A checksum is a proof.

**Making a list** is one command, run in the folder with the files:

```sh
sha256sum *.csv > SHA256SUMS
```

Do that when you put something away for long, or before you send large files to somebody.

**Checking** it is the other one, `sha256sum -c SHA256SUMS`. The usual mistake is to be in another folder:

```
sha256sum: books-2017.csv: No such file or directory
books-2017.csv: FAILED open or read
```

`FAILED open or read` means the file wasn't found. Only `FAILED` alone means that the contents are
different.

Things to know:

- Files that aren't in the list aren't checked, and `sha256sum` doesn't mention them. `notes.txt` is one.
- With many files, `sha256sum -c --quiet SHA256SUMS` prints only the ones with a problem. The exit status
  is 0 if everything fits, so it works in a script with `&&` or `if`.
- A checksum says **that** a file has changed, not what or why. To repair it, you need another copy.

You will meet checksums on download pages as well. There they show that a file has arrived complete. On a
Mac, the command is `shasum -a 256`.
