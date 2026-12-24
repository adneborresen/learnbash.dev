---
title: "invalid option"
description: The program doesn't know an option you gave it. Usually a typo, one dash instead of two, or a file name that starts with a dash.
category: Running commands
keywords: ["invalid option --", "unrecognized option", "illegal option --", "unknown option", "bad option", "file name starts with dash", "Try --help for more information", "unexpected argument found"]
related: [commands/man, commands/help, guides/get-help, commands/rm]
exercises: [ask-for-help, names-that-bite]
setup: |
  printf 'lamp,2\ndesk,1\n' > orders.csv
  printf 'to do: prices\n' > ./-draft.txt
---

## What it means

```run
cat -l orders.csv
```

```output
cat: invalid option -- 'l'
Try 'cat --help' for more information.
```

`cat` has no option `-l`, and stopped before it did anything. Other programs word it differently:
`unrecognized option`, `unknown option`, `bad option`, or, often on a Mac, `illegal option`. In Ubuntu 26.04,
many commands say `error: unexpected argument '-l' found`, [without their name](/guides/ubuntu-26-04/).

## Look the option up

The same letter means different things to different programs: `grep -n` shows line numbers, `sort -n`
sorts by number. `--help` lists what this program knows. Search it with `grep`:

```run
cat --help | grep number
```

```output
  -b, --number-nonblank    number nonempty output lines, overrides -n
  -n, --number             number all output lines
```

`man cat` explains the options in full. The commands of Bash itself, such as `cd` or `read`, show their
options with the message, and `help cd` explains them:

```run
cd -x
```

```output
-bash: cd: -x: invalid option
cd: usage: cd [-L|[-P [-e]] [-@]] [dir]
```

## One dash or two

After one dash, every letter is an option of its own. `-size` means `-s -i -z -e`:

```run
ls -size
```

```output
ls: invalid option -- 'z'
Try 'ls --help' for more information.
```

Long names need two dashes, and have to be spelled the way the help shows them:

```run
ls --sort-by=size
```

```output
ls: unrecognized option '--sort-by=size'
Try 'ls --help' for more information.
```

Here it's `ls --sort=size`, or `ls -S` for short. A few programs, `find` among them, use one dash for
long names: `find . -name '*.csv'`.

## A file name that starts with a dash

The program can't tell such a name from an option:

```run
rm -draft.txt
```

```output
rm: invalid option -- 'a'
Try 'rm ./-draft.txt' to remove the file '-draft.txt'.
Try 'rm --help' for more information.
```

Put `./` in front of the name, or `--` before it. `--` means: no more options from here on.

```run
cat ./-draft.txt
cat -- -draft.txt
```

```output
to do: prices
to do: prices
```

It also happens when you never typed the name yourself, because `*` found it:

```run
wc -l *
wc -l ./*
```

```output
wc: invalid option -- 'd'
Try 'wc --help' for more information.
 1 ./-draft.txt
 2 ./orders.csv
 3 total
```

In scripts, always write `./*` and `rm -- "$file"`. A file called `-rf` would otherwise be a valid
option.

## A dash that isn't one

Some web pages and word processors turn `-` into the longer `–`. That doesn't start an option, so `ls`
takes it for a file name:

```run
ls –l
```

```output
ls: cannot access '–l': No such file or directory
```

They look nearly the same in the terminal. Type the dash yourself.

## The option works on another machine

Programs of the same name differ. A Mac has the BSD versions of `sed`, `date`, `ls` and `grep`, and
Alpine Linux normally has BusyBox, which knows fewer options than GNU. Look at the help on the machine
where the command has to run. Old versions also lack newer options: `PROGRAM --version` tells you which
one you have.

## Usual mistakes

- **An option for the script given to Bash.** `bash --dry-run deploy.sh` gives `--dry-run` to Bash, which
  doesn't know it. `bash deploy.sh --dry-run` gives it to the script.
- **A space after the dash.** In `ls - l`, both are names, and the message is `cannot access '-'`.
