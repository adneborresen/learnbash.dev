---
id: pass-it-on
title: Pass it on
module: your-shell
concept: "Handing a variable to the programs you start"
introduces: [export]
reuses: [variables, echo, cat, "./"]
check: state
---

## Story

The label printer of every branch uses the same program, `~/make-label.sh`. It reads the branch from
a variable called `BRANCH`, so nobody has to change the program. Ines at the new branch in Porto has
set the variable. `echo $BRANCH` shows it. The program still says there is none.

## Goal

Run `./make-label.sh` so that it knows the branch is `Porto`. It then writes `~/label.txt`, which
starts with the line `From: branch Porto`. Leave `make-label.sh` as it is.

First see for yourself what Ines saw: set the variable, look at it with `echo`, and run the program.

## Hint 1

The variable exists, but only in the shell you are typing in. The program is a separate process, and
it gets a copy of some variables only: the ones you have marked for passing on.

## Hint 2

`export BRANCH` marks the variable. From then on, every program you start from this shell gets a
copy of it. You can set and mark a variable in one step: `export NAME=value`.

## Hint 3

```sh
export BRANCH=Porto
./make-label.sh
```

Mind the capitals, and write the name after `export` without a `$`.

## Explanation

Every program you start is a process of its own. When Bash starts one, it hands over a list of
variables, the **environment**. An ordinary variable isn't on that list. **`export`** puts it there:

```sh
BRANCH=Porto          # only this shell knows it
export BRANCH         # now programs started from here get it too
export BRANCH=Porto   # both in one step
```

You only need `export` once per variable. Later changes to the value are passed on as well.

For a command like `echo $BRANCH` it makes no difference. There Bash fills in the value itself,
before `echo` runs. That's why the variable looked fine to Ines although the program never saw it.

What to know:

- The program gets a **copy**. If it changes the variable, your shell doesn't notice.
- `export $BRANCH` is a common slip. Bash fills in the value first, so it exports a variable called
  `Porto`.
- To give a variable to a single command, write it in front: `BRANCH=Porto ./make-label.sh`. Nothing
  is set in your own shell then.

Some variables are exported from the start, for example `HOME` (your home folder) and `PATH`, which
you will meet soon. `env` lists them all. By custom, exported variables have capital letters and
your own short-lived ones small letters. Bash treats both the same.

An exported variable, too, is gone when you close the terminal.
