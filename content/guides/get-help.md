---
title: Get help on the command line
description: Find out what a command does and which options it has with --help, man and help, and how to read what they print.
category: Start here
keywords: [manual, man pages, documentation, how to use a command, list of options, synopsis, get help for a command, help with a command]
related: [commands/man, commands/help, commands/type, guides/keyboard-shortcuts, guides/commands-from-an-ai]
exercises: [ask-for-help, read-the-manual]
setup: |
  printf 'desk lamp\nbookend\npen tray\n' > stock.txt
---

Nobody remembers every option. People who seem to are quick at looking them up. There are three
places to look, and you rarely have to leave the terminal.

| Question | Ask |
|---|---|
| Which options does this command have? | `sort --help` |
| How exactly does it work? | `man sort` |
| And if it's part of Bash, such as `cd`? | `help cd` |
| Which command does what I want? | `man -k copy` |
| What does this whole line do? | [the command explainer](/explain/) |

## A summary: `--help`

Nearly every program answers to `--help`:

```run
wc --help | head -n 5
```

```output
Usage: wc [OPTION]... [FILE]...
  or:  wc [OPTION]... --files0-from=F
Print newline, word, and byte counts for each FILE, and a total line if
more than one FILE is specified.  A word is a nonempty sequence of non white
space delimited by white space characters or by start or end of input.
```

The text can be long. Send it to `grep` with a word you're looking for:

```run
sort --help | grep -i reverse
```

```output
  -r, --reverse               reverse the result of comparisons
```

A few programs only know `-h`, but that isn't safe to guess: `ls -h` and `sort -h` do something
else.

## Read the usage line

The line after `Usage:` (or under SYNOPSIS in a manual page) says what the command expects, in a
small language:

```sh
cp [OPTION]... SOURCE... DIRECTORY
```

| Written | Means |
|---|---|
| `SOURCE` | Put your own word here |
| `[ ]` | You can leave this out |
| `...` | You can give several of these |
| `a \| b` | One or the other |
| `-n, --lines=NUM` | A short and a long spelling of the same option, which takes a number |

So `cp` needs at least one source, and the last word is the folder. Short options can be joined:
`ls -l -a` is `ls -la`. An option with a value can be written `-n 3`, `-n3` or `--lines=3`.

```run
head -n 1 stock.txt
head --lines=1 stock.txt
```

```output
desk lamp
desk lamp
```

A bare `--` means "no more options after this". It's how you name a file that starts with a dash.

## The manual: `man`

```sh
man sort
```

It opens in a viewer. These keys are all you need:

| Key | Does |
|---|---|
| Space, `b` | One screen down, one screen up |
| `/word` then Enter | Search forward |
| `n`, `N` | Next match, previous match |
| `q` | Leave |

To find an option, search for it with some space in front: `/  -k` finds the place where `-k` is
explained, and not every mention of it.

A page always has the same parts: NAME says in one line what the command is for, SYNOPSIS how to
call it, OPTIONS what each option does. EXAMPLES, if there are any, are near the end: press `G` to
go there.

The manual has numbered sections, because a command and a file can have the same name. 1 is
commands, 5 is file formats, 8 is commands for administrators. `man passwd` explains the command,
`man 5 passwd` the file `/etc/passwd`. Without the number, you get the first one it finds.

## Part of Bash: `help`

Some commands aren't programs, but part of the shell. They have no manual page of their own. `type`
tells you which kind it is:

```run
type cd
type sort
```

```output
cd is a shell builtin
sort is /usr/bin/sort
```

For a builtin or a keyword such as `if`, ask Bash itself. `-d` prints one line only:

```run
help -d cd
help export | head -n 2
```

```output
cd - Change the shell working directory.
export: export [-fn] [name[=value] ...] or export -p
    Set export attribute for shell variables.
```

`man bash` contains all of this as well, on one very long page.

## You don't know the name of the command

`man -k` searches the short descriptions of all manual pages. `apropos` is the same command:

```run
man -k 'copy' | grep files
```

```output
cp(1) - copy files and directories
install(1) - copy files and set attributes
```

One word works better than a sentence. If nothing is found on your own machine, the list may not
have been made yet: `sudo mandb` does that on Ubuntu and Debian.

The [reference](/reference/) on this site can be searched by what you want to do, such as "count
lines".

## Read the error message

It usually has three parts: who is speaking, about what, and what's wrong.

```run
sort stok.txt
```

```output
sort: cannot read: stok.txt: No such file or directory
```

`sort` ran, so the command is right. The name after it isn't. When the last part doesn't mean
anything to you, look for it among the [error messages](/reference/#errors), or search the web for
that part without your own file names.

## Try it safely

The quickest way to understand an option is often a small file of three lines and a look at what
comes out. Commands that only print (`sort`, `cut`, `grep`, `sed` without `-i`) don't change the
file. For those that do, work on a copy. Some have a rehearsal: `rsync -n` and `make -n` show what
they would do.

## Ask an AI

It explains a command or an error message quickly, and is sometimes wrong without saying so. [How to check its
answers](/guides/commands-from-an-ai/) before you run them, and how to ask so that they fit.

## Ask somebody

When you're stuck, a good question gets a quick answer. Give the command exactly as you typed it,
all of what it printed, what you expected, and the system (`cat /etc/os-release`, `bash --version`).
Copy the text, not a picture of it. Check for passwords and customers' names before you paste.
