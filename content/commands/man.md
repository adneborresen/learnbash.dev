---
title: man
description: Opens the manual of a command, with all its options. The help that's always there.
category: Disk and system
keywords: [manual, documentation, help, command options, man page, how to use a command, apropos, whatis]
usage: man [OPTION]... [SECTION] NAME
options:
  - flags: ["-k"]
    arg: WORD
    text: Search the names and one-line descriptions of all manuals for a word.
  - flags: ["-f"]
    text: Show only what the command does, in one line.
  - flags: ["-a"]
    text: Show the manuals of this name from all sections, one after the other.
  - flags: ["-w"]
    text: Show where the manual's file is instead of opening it.
related: [commands/help, commands/less, guides/get-help, commands/type]
exercises: [read-the-manual, ask-for-help]
---

## Open a manual

```sh
man ls
```

The manual opens in `less`, so the same keys work:

| Key | Does |
|---|---|
| Space, `b` | a page forwards, a page back |
| `/word` then Enter | search for a word |
| `n`, `N` | next match, previous match |
| `g`, `G` | to the start, to the end |
| `q` | leave |

To find what an option does, search for it with some spaces in front: `/   -t`. The option's own
paragraph begins the line that way; other places only mention it.

## How to read the first lines

The part called SYNOPSIS shows how the command is written:

```
cp [OPTION]... [-T] SOURCE DEST
cp [OPTION]... SOURCE... DIRECTORY
```

What's in square brackets can be left out. `...` means "one or more of these". Words in capitals stand
for something of yours, here file names. The two lines are two ways to use it.

Many manuals have a part called EXAMPLES near the end. `G` takes you there.

## You don't know the command's name

`-k` searches the short descriptions of all manuals:

```run
man -k calendar
man -k 'space usage'
```

```output
cal(1) - display a calendar
df(1) - report file system space usage
du(1) - estimate file space usage
```

The number in brackets is the section. If `-k` never finds anything, its index is missing: on most
systems, `sudo mandb` creates it. `-f` shows the same line for a name you know:

```run
man -f passwd
```

```output
passwd(1) - change user password
passwd(5) - password file
```

## Sections

The same name can be a command and a file. Put the section in front to choose:

```sh
man 5 passwd
```

| Section | Contains |
|---|---|
| 1 | commands |
| 5 | file formats and settings files |
| 7 | overviews, such as `man 7 regex` |
| 8 | commands for administrators |

## Search it without opening it

In a pipe, `man` prints everything at once:

```sh
man ls | grep 'largest first'
```

```
       -S     sort by file size, largest first
```

## Other help

- `COMMAND --help` prints a short version, often enough to find an option: `grep --help`.
- Commands that belong to Bash itself, such as `cd` and `read`, are described by `help cd`. Their
  manual is a part of the very long `man bash`.

## Usual mistakes

- **Stuck in the manual.** Press `q`.
- **"No manual entry" or "No entry for … in the manual"**: it's a shell built-in (try `help NAME`), the
  name is misspelt, or the manuals aren't installed, which is common in containers.
- **An option from the web doesn't exist.** The manual on *your* machine describes *your* version.
  macOS and Linux often differ.
