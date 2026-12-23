---
id: what-is-running
title: What is running?
module: processes
concept: "Listing the running programs of the whole machine"
introduces: [ps]
reuses: [grep, "|", less]
check: answer
answer_label: "Number of copies"
expected_answer: "4"
---

## Story

When a courier rings at the warehouse gate, a message should pop up on the screens in the office. Since
this morning it pops up again and again for every ring. The program behind it is called `gate-bell`, and
one copy of it is enough. Sigrid thinks that it was started several times: by the machine itself, and
then by colleagues who didn't notice that it was already running.

## Goal

Find out how many copies of the program `/opt/shop/gate-bell` are running on this machine right now, and
enter the number. Count all of them, whoever started them.

Type `ps` first. It lists running programs, but only those that belong to your own terminal. So you need
a way to see the others as well.

## Hint 1

`ps` can show the programs of all users, also those without a terminal, if you ask for more. The list is
long, so read it in `less` or let `grep` pick the lines. But don't count without reading: what exactly is
running in each line?

## Hint 2

`ps aux` lists everything that is running, one program per line. The first column is the user, the last
one is the command. On the screen, long commands are cut off at the edge; behind a pipe, `ps` prints them
in full. A line counts if `gate-bell` is the program that runs, not only a word that some other program
was given.

## Hint 3

Run `ps aux | grep gate-bell`. You get 6 lines. In one of them, a colleague is watching the log file of
the bell. Another one is your own `grep`, which has the word `gate-bell` in its command, too. Neither of
them rings a bell.

## Explanation

A running program is called a **process**. If the same program is started four times, there are four
processes, and each of them does its work without knowing about the others. **`ps`** lists processes.
Without options it only shows those of your terminal, usually the shell and `ps` itself.

**`ps aux`** shows all of them:

```
USER       PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root       871  0.0  1.8   2252  1644 ?        Ss   07:02   0:00 /bin/bash /opt/shop/gate-bell
learner   2290  0.0  2.4   5948  2256 ?        S    09:40   0:00 tail -f /var/log/gate-bell.log
```

| Column | Meaning |
|---|---|
| `USER` | who the process belongs to |
| `PID` | its number (process ID); every process has its own |
| `%CPU`, `%MEM` | how much of the processor and the memory it uses |
| `TTY` | its terminal; `?` means that it has none and runs by itself |
| `START`, `TIME` | when it was started, and the processor time it has used so far |
| `COMMAND` | the program with its arguments; on the screen, `ps` cuts it off at the edge |

`gate-bell` is a script, so the command begins with the program that carries it out, `/bin/bash`. Names in
square brackets, like `[kthreadd]`, are parts of Linux itself.

`ps -ef` is another way to list everything. Its columns are slightly different: `PPID` is the number of
the process that started this one. You will meet both spellings, and it doesn't matter which one you use.
`aux` is written without a dash.

The usual mistake is to believe the number of lines. `grep` looks at the **whole line**, so it finds every
process that has the word anywhere in its command. And the shell starts both sides of a pipe at the same
time, so the list nearly always contains the `grep` you are searching with. Even when no bell is running,
`ps aux | grep gate-bell` prints a line. A way to look for programs by their name comes next.
