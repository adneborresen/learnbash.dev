---
id: do-it-to-each
title: Do it to each
module: many-files
concept: "Running a command on everything find finds"
introduces: ["find -exec"]
reuses: ["find -type", chmod, "ls -l", permissions, echo]
check: state
---

## Story

A supplier has sent a USB stick with its manuals, and Joanna has copied them to `~/manuals`. Most USB
sticks don't store Linux permissions, so every single file arrived with permission to be run as a
program. When she double-clicks a manual now, her computer asks whether to open it or to execute it.

## Goal

Take the execute permission (`x`) away from **every file** in `~/manuals` and all the folders in it, 24
files altogether. Everything else about them stays as it is.

The **folders must keep** their `x`. For a folder it means something else: without it, nobody can go
in or open the files inside.

You have used `chmod u+x FILE` to give this permission. `chmod u-x FILE` takes it away. Look at
`ls -l ~/manuals/lamps` before and after.

## Hint 1

`find` can list the 24 files, and only the files. Many of their names have spaces, so you don't want to
type or copy them. But `find` can do more than print what it finds: it can start a command and give it
the names.

## Hint 2

After your tests, write `-exec`, then the command, then `{} +`. The `{}` stands for the names that were
found, and the `+` says that the command ends here.

To see what would happen, let `echo` print the command first:

```sh
find ~/manuals -type f -exec echo chmod u-x {} +
```

## Hint 3

Take the `echo` out:

```sh
find ~/manuals -type f -exec chmod u-x {} +
```

`-type f` is what keeps the folders safe.

## Explanation

**`-exec`** makes `find` run a command on what it finds. It has two forms, and the end of the command
tells them apart:

| Form | What runs |
|---|---|
| `-exec chmod u-x {} +` | `chmod u-x FILE FILE FILE …`: one command with all the names |
| `-exec chmod u-x {} \;` | `chmod u-x FILE`, then `chmod u-x FILE`, … : one command for each file |

Take **`+`** if the command accepts many files at once, as `chmod`, `rm`, `cat` and `grep` do. It is much
faster, because starting a program takes time. (With thousands of files, `find` starts a second or third
command when one gets too long.) The `{}` has to come right before the `+`.

Take **`\;`** if the command can handle only one file at a time, or if the name is needed in another
place or twice. This makes a copy of each file next to it:

```sh
find ~/manuals -name '*.txt' -exec cp {} {}.bak \;
```

The backslash is for the shell: a bare `;` would end your command line there, and `find` would never see
it.

Spaces in the names did no harm, although there were no quotes around `{}`. `find` hands each name
directly to the command, in one piece. The shell doesn't get a chance to split it.

What goes wrong most often:

- **``find: missing argument to `-exec'``**: the `+` or `\;` at the end is missing, or there is no space
  before it.
- **`-type f` forgotten.** Then the folders lose their `x` as well. Nothing can get into them any more,
  not even the command you have just started, and you see `Permission denied` for file after file.
