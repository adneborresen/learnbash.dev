---
id: intact-or-not
title: Which download is broken?
kind: drill
level: Easy
topics: [archives]
check: answer
answer_label: Damaged file
expected_answer: photos.part07
other_ways:
  compare-the-lists: "Make your own list and compare it with the photographer's. `diff` prints only the lines that differ, so you see both checksums of the damaged part."
---

## Task

The photographer has sent the product photos as one big archive in twelve parts. They are in
`~/download`, but they can't be put together: one of the parts was damaged on the way. All parts
have the size they should have.

The photographer also sent `SHA256SUMS`, a list with the checksum of every part, made before
sending.

Which part is damaged? Enter its name, for example `photos.part00`.

## Hint 1

Don't compare the long numbers by eye. The program that makes such checksums can also read a list of
them and compare it with the files.

## Hint 2

`sha256sum` has an option for that, `-c` (check). The list names the files without a folder, so you
have to be in the folder they are in.

## Explanation

```sh
cd ~/download
sha256sum -c SHA256SUMS
```

A checksum is calculated from every byte of a file. `sha256sum -c` calculates it again for each file
in the list and compares. It prints `OK` or `FAILED` for each one and ends with a warning if any
didn't match. With `--quiet` it only prints those that failed, which is better for long lists:

```
photos.part07: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

One character in the middle of `photos.part07` is different. Its size and date are right, so `ls -l`
can't show that. A checksum does: one changed byte gives a completely different number.

If you run it in your home folder, as `sha256sum -c ~/download/SHA256SUMS`, it says
`No such file or directory` and `FAILED open or read` for every part. That doesn't mean they are all
damaged. It looks for `photos.part01` in the folder you are in.

The exit status is 0 only if all files are intact, so a script can use it before it goes on:

```sh
sha256sum --quiet -c SHA256SUMS && cat photos.part* > photos.tar
```

A checksum shows damage. It protects against forgery only if you got the list some other way than
the files: whoever can replace a file on a server can usually replace the list next to it.
