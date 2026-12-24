---
id: who-has-the-file
title: Who has the file?
module: processes
concept: "Finding the process that has a file open"
introduces: [lsof]
reuses: [tail, ps, pgrep, cat]
check: answer
answer_label: "Name of the program or its process ID"
expected_answer: "till-demo"
---

## Story

Since this morning, orders that nobody has placed turn up in `/srv/shop/orders.csv`. They all begin with
`TEST`. Soledad suspects `order-import`, because its command line contains the name of the file. But the
import says in its log, `/var/log/order-import.log`, that it only reads the file once at the start and
closes it again.

So it must be another program that has the file open. Its command line doesn't say so.

## Goal

Find out which program **has `/srv/shop/orders.csv` open for writing** at the moment. Enter its name or its
process ID.

Reading alone does no harm: a program that only reads the file isn't the one you are looking for.

## Hint 1

`ps` and `pgrep` show how a program was started. What it has opened since then isn't in there. But the
system knows of each process which files it has open, and there is a command that lists them.

## Hint 2

The command is `lsof`, short for "list open files". Give it the name of a file, and it shows only the
processes that have this one open. The column `FD` tells you what for. The letter after the number is `r`
for reading, `w` for writing, or `u` for both.

## Hint 3

Run `lsof /srv/shop/orders.csv`. Enter the `COMMAND` or the `PID` of the line that has a `w` in the
column `FD`.

## Explanation

Before a program can read or write a file, it has to **open** it. It then has it open until it closes it, or
until the program ends. **`lsof`** shows which process has which file open right now:

```
$ lsof /srv/shop/orders.csv
COMMAND    PID    USER FD   TYPE DEVICE SIZE/OFF NODE NAME
tail      1290 learner 3r   REG    0,2      148 1465 /srv/shop/orders.csv
till-demo 1874 learner 5w   REG    0,2      148 1465 /srv/shop/orders.csv
```

`FD` is the file descriptor. You already know the first three: `0` is the standard input, `1` the output,
`2` the error messages. Files that a program opens itself get higher numbers.

| Command | Shows |
|---|---|
| `lsof FILE` | who has this file open |
| `lsof +D FOLDER` | who has something open in this folder or below it |
| `lsof -p 1874` | everything that process 1874 has open |

Usual mistakes:

- **Looking for the file name in `ps`.** `order-import` has it in its command line, but closed the file long
  ago. `till-demo` doesn't have it there, and writes into it.
- **No output, so nobody uses it?** `lsof` shows this very moment. A program that opens the file once a
  minute, writes a line, and closes it again is easily missed. And as an ordinary user you only see the
  files of your own processes. For the others, you have to be the administrator.
- **`COMMAND` is cut off** after nine characters. The `PID` is exact, and `ps -fp PID` shows the rest.

You need `lsof`, too, when the disk is full although you have just deleted a huge log file. As long as a
program still has it open, the file goes on taking up space, only without a name. `lsof | grep deleted`
finds it. The space becomes free when that program closes the file or ends.
