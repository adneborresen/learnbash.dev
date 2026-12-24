---
id: where-things-live
title: Where things live
module: servers
concept: "The folders in which every Linux system keeps settings, logs and programs"
introduces: [file system layout]
reuses: [cat, ls, tail, absolute path]
check: answer
answer_label: "Name of the printer"
expected_answer: "loft"
---

## Story

Every evening at half past nine, a program called `label-print` prints the address labels for the next
morning, on four printers in four rooms. This morning, 61 labels were missing. Anjali wants to look at
the printer that let them down. She has walked past all four, and they all show a green light.

The colleague who installed the program works somewhere else now. He has left an old copy of the
settings in your home folder, and no other explanation.

## Goal

Find out which printer didn't answer **last night**, and enter its name. You need two things for that:

- the **log** of `label-print`: it knows the number of the printer
- the **settings** that `label-print` uses: they say which name belongs to which number

Neither is in your home folder. You don't have to search the whole machine for them, though. Linux sorts
files by what they are for, and logs and settings each have their own place, the same on every system.
But look closely: files with the same name exist in other places too, and those don't count.

## Hint 1

Begin at the top with `ls /`. Two of the folders there matter here. One is for everything that changes
while the system runs, and logs are in a folder inside it. The other is for settings. Their names are
older than most of us and don't explain themselves.

## Hint 2

Logs are in `/var/log`, settings in `/etc`. Programs themselves are in `/usr/bin`, and files that nobody
will miss are in `/tmp`. So read the log first, and see what happened last night. Then look up the
number in the settings.

## Hint 3

Run `tail /var/log/label-print.log`. Among the lines of last night there is one with `ERROR`, and it says
which printer it was. Then `cat /etc/label-print.conf` shows the name for that number.

## Explanation

On other systems a program often has a folder of its own, with everything in it. Linux sorts by purpose
instead:

| Folder | What is in it | Here |
|---|---|---|
| `/etc` | the settings of the system and its programs, as text files | `label-print.conf` |
| `/var/log` | logs: what has happened | `label-print.log` |
| `/usr/bin` | the programs | `label-print` |
| `/usr/share` | what comes with a program: examples, texts, manual pages | the example settings |
| `/tmp` | files for the moment; everybody may write here, and nothing is kept for long | somebody's experiment |
| `/home` | one folder for each person | the old copy |

(`etc` once meant "et cetera". `var` is for what varies.)

So the place tells you what a file is worth. There were four files called `label-print.conf`, each with
a different name for printer 3. Only the one in `/etc` is used. The one in `/tmp` was an experiment, the
one in `/usr/share` is an example, and the one in your home folder is a memory.

When something doesn't work on a server you have never seen, this is the way to start: what does the log
in `/var/log` say, and what do the settings in `/etc` say? Bigger programs have a folder of their own in
both places, such as `/var/log/nginx` and `/etc/nginx`.

Three things that may surprise you:

- Ordinary users may read most of `/etc`, but only the administrator may change it. Some logs are only
  for the administrator, too.
- On many systems, part of the logs isn't in files, but in a database called the journal. The command
  `journalctl` shows it.
- `/usr/local/bin` is for programs that somebody installed by hand. Updates of the system leave them
  alone.

`man hier` lists all the folders and what they are for.
