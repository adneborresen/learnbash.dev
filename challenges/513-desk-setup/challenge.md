---
id: desk-setup
title: "Review: settle in"
module: your-shell
concept: "Review: a terminal that is ready for work"
introduces: []
reuses: [PATH, export, alias, .bashrc, quoted variables, "{ , }", "sort -nr", head, mkdir, "|"]
check: state
---

## Story

You are staying, and from today this machine is yours. You will join the night shift, and several
times a night you will look up who is working and what is running out. Set the terminal up once, so
that every new one is ready for that.

## Goal

In **every new terminal**, and in any folder:

- `rota` prints who works in your team this week. It is a program in `~/bin`. Every program in that
  folder can be started by its name.
- `rota` knows your team. It reads the name from the variable `TEAM`, which has to be `Night shift`.
- `low` prints the five lines of `~/stock.txt` with the smallest numbers, the smallest first.

All other commands work as before, and the settings that are already in `~/.bashrc` stay.

You also need 26 folders for the weekly plans: `~/plans/week-01`, `~/plans/week-02` and so on up to
`~/plans/week-26`.

## Hint 1

Three of the four things are settings. Get each one to work here first. Then think about where it
has to be written down so that the next terminal has it too.

## Hint 2

Look closely at the details: the team's name consists of two words. The program has to receive it,
and not only your shell. And the stock figures are numbers, so 9 comes before 12, and 12 before 100.

## Hint 3

Before you check, open a new shell and go to another folder. Does `rota` show the night shift, does
`low` start with the smallest number, and do the old commands still work? At the end the file has
your new lines and all of the old ones, and the folder for the plans holds 26 folders with
two-digit numbers.

## Explanation

One way to do it is these three lines at the end of `~/.bashrc`:

```sh
PATH="$HOME/bin:$PATH"
export TEAM="Night shift"
alias low='sort -n ~/stock.txt | head -n 5'
```

Each line needs a different kind of care:

| Line | Without the care | You would see |
|---|---|---|
| `PATH` | no `$PATH` at the end | `ls: command not found` |
| `TEAM` | no `export` | `rota` doesn't know the team, though `echo $TEAM` shows it |
| `TEAM` | no quotes | the value is only `Night` |
| `low` | no quotes | `alias: -n: not found`, and there is no `low` |
| `low` | no `-n` | 100 before 12, 12 before 9 |

The folders are one command, `mkdir ~/plans/week-{01..26}`. They don't belong in `~/.bashrc`:
folders stay by themselves, settings don't.

Your `~/.bashrc` will grow over the years. A short comment above each line, starting with `#`,
reminds you later why it is there. Many people keep a copy of the file and take it along to every
new machine.

You have now given instructions to the shell that it carries out without you. The next part does the
same with whole tasks: you will write your first scripts.
