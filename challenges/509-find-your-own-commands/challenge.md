---
id: find-your-own-commands
title: Your own commands
module: your-shell
concept: "PATH: where Bash looks for programs"
introduces: [PATH]
reuses: [variables, quoted variables, export, type, echo, cat, ls]
check: state
---

## Story

Hiroshi wrote three small programs for the daily figures and put them into `~/bin`. The one you
start is `day-report`; it calls the other two, `count-orders` and `best-seller`, by their names. On
his machine he simply types `day-report`, in any folder. Here Bash answers
`day-report: command not found`.

## Goal

Make Bash look for programs in `~/bin` too, whatever folder you are in, and **in addition to** all
the places where it looks already. Then run

```sh
day-report
```

It writes `~/day-report.txt` with the number of orders and the best seller. Both must be filled in.
Leave the three programs as they are. This terminal is enough; making a setting permanent comes
next.

## Hint 1

`ls ~/bin` shows that the programs are there. But Bash doesn't search the whole disk for a command.
It has a list of folders, and `~/bin` isn't on it. You can see the list with `echo $PATH`.

## Hint 2

`PATH` is an ordinary variable: folders with a `:` between them. Give it a new value that consists
of your folder, a `:`, and everything that was in it before. You get the old value with `$PATH`.

Running the program with its full path isn't enough: then `day-report` starts, but it can't find its
two helpers.

## Hint 3

```sh
PATH="$HOME/bin:$PATH"
```

`$HOME` is your home folder, like `~`, and it also works inside quotes. After that, type
`day-report` and look at the result with `cat ~/day-report.txt`.

## Explanation

When you type a name without a slash, and it is neither an alias nor a builtin, Bash looks for a
file with that name in the folders listed in **`PATH`**, one after the other. The first match runs.
If no folder has one, you see `command not found`, even when the file is right in front of you.

```sh
echo $PATH                  # /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
PATH="$HOME/bin:$PATH"      # your folder first, then everything from before
type day-report             # day-report is /home/learner/bin/day-report
```

`PATH` is exported from the start, so programs you run get the longer list too. That is how
`day-report` finds its two helpers. With the full path, `~/bin/day-report`, Bash finds this one
program, but the list stays short, and the helpers are missing.

**The classic accident** is to forget the `$PATH` at the end. `PATH="$HOME/bin"` throws away the old
list, and suddenly even `ls` is `command not found`. Nothing is broken on the disk. The list belongs
to this terminal only, so a new terminal has the good one again.

Which end should your folder go to? In front, your programs win when two have the same name. At the
end, the system's own win.

Write the whole path. With only `bin`, Bash would look for a folder of that name inside the one you
are in, and find your programs from your home folder but nowhere else.

The current folder is not in `PATH`, on purpose. Otherwise a file called `ls` in some downloads
folder could run instead of the real one. That's why you type `./deploy.sh` for a program that lies
next to you.

`~/bin` is the traditional place for your own programs; `~/.local/bin` is a newer one. On Ubuntu and
Debian, both are added to `PATH` when you log in, if the folders exist.
