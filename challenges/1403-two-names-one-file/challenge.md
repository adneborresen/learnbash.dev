---
id: two-names-one-file
title: "Two names, one file"
module: storage
concept: "Hard links and the number behind a name"
introduces: ["ln", "inode"]
reuses: ["ln -s", "cp", "ls -l", "rm", "echo", ">>"]
check: answer
answer_label: "Name of the file"
expected_answer: "delay.txt"
---

## Story

Deeqa is working on the shop's reply to complaints, `~/desk/reply.txt`. This morning Ivan prepared five
templates from it, in `~/templates`. An hour later, a customer got a mail that ended in the middle of a
sentence: one of the templates changes whenever Deeqa changes her draft, although it is in another
folder and nobody opens it.

She has put the text back as it was, so all six are the same again. Before she writes another word, she
wants to know which template it is.

## Goal

Enter the name of the one file in `~/templates` that **is** `~/desk/reply.txt`, under a second name. The
others only have the same contents.

A file with two names is easy to make, and that is probably what happened to Ivan. Try it with a
harmless file first:

```sh
ln ~/desk/notes.txt ~/desk/second-name.txt
```

Change one with `echo "one more line" >> ~/desk/notes.txt`, read the other, and then see what
`ls -l ~/desk` says about the two.

## Hint 1

Contents, size and date won't help: they are the same for the copies too. But every file has a number
of its own on the disk, and a name in a folder only leads to that number. A copy has its own. A second
name leads to the same one.

## Hint 2

`ls -i` prints that number, the **inode** number, in front of each name. Together with the usual
details that is `ls -li`. In those details, the number after the permissions says how many names the file
has. Careful: a file with two names doesn't have to be Deeqa's.

## Hint 3

Run `ls -li ~/desk/reply.txt ~/templates` and look at the first column. One line in the templates begins
with the same number as `reply.txt`. Enter its name.

## Explanation

The disk keeps a numbered record for each file, the **inode**: its owner, its permissions, its date, and
where its contents are. The name isn't part of it. A folder is a list of names, each with a number:

```
4711  /home/learner/desk/reply.txt
4711  /home/learner/templates/delay.txt      the same file
4712  /home/learner/templates/complaint.txt  another file with the same text
```

A second name is called a **hard link**. `ln` without `-s` makes one. After that, both names are equal.
Neither is the original, and a change through one is seen through the other. That's how `delay.txt` got
every word that Deeqa typed.

| | Makes | If the first name is deleted |
|---|---|---|
| `cp a b` | a second file with its own contents | the copy stays |
| `ln a b` | a second name for the same file | the file stays, under the name `b` |
| `ln -s a b` | a small file with the path `a` in it | the link is broken |

That also explains what `rm` does: it removes a **name**. The contents only go when the last name is gone
and no program has the file open any more.

`ls -l` shows the number of names after the permissions. Most files have `1`, and `return.txt` and
`exchange.txt` had `2` as well, because they are two names for yet another file. The `2` tells you that
there is a second name somewhere, but not where. For that, compare the inode numbers, or let `find`
search: `find ~ -samefile ~/desk/reply.txt`.

Hard links have limits. Folders can't have them, and both names must be on the same disk, because each
file system counts its inodes for itself. And some programs save a file by writing a new one and giving
it the old name (`sed -i` does). The new file has a new inode, so the two names go separate ways, without
a message.

That's why a symbolic link is the better choice when you want a shortcut: everybody can see it, and where
it leads. Hard links are common in backups, where 30 days can share one copy of every file that hasn't
changed.

To make `delay.txt` a real copy, copy it under a new name and move that over the old one.
