---
title: "Process substitution: `<(command)`"
description: Use a command's output where a file name is expected, for example to compare two outputs with diff.
category: Input and output
keywords: ["<( )", ">( )", compare output of two commands, command output as file, diff two commands, temporary file, while read variable lost]
related: [commands/diff, syntax/read-lines, syntax/pipe, syntax/command-substitution, commands/comm]
exercises: [compare-without-files, in-both-lists, only-in-the-first]
setup: |
  printf 'sofa\nlamp\ndesk\n' > shop.txt
  printf 'desk\nchair\nlamp\n' > warehouse.txt
---

## Compare two outputs

`diff` wants two files. Here, both lists should be sorted first. `<( )` runs a command and gives `diff` a name
under which it can read the output:

```run
diff <(sort shop.txt) <(sort warehouse.txt)
```

```output
0a1
> chair
3d3
< sofa
```

No temporary files are left behind. A pipe couldn't do this, because a command has only one input, and `diff`
needs two.

## What Bash does

It replaces `<( … )` by a file name:

```run
echo <(sort shop.txt)
```

```output
/dev/fd/…
```

The command reads from this name as from a file, while `sort` is still writing at the other end. So it works for
every command that takes file names:

```run
comm -12 <(sort shop.txt) <(sort warehouse.txt)
paste -d ' ' <(seq 3) shop.txt
```

```output
desk
lamp
1 sofa
2 lamp
3 desk
```

## Read it in a loop

`< <(command)` makes the output the input of a loop. The first `<` is the normal redirection from a file, the
second belongs to `<( )`, and there must be a space between them:

```run
count=0
while read -r product; do
  count=$(( count + 1 ))
done < <(grep -v sofa shop.txt)
echo "$count products"
```

```output
2 products
```

With `grep … | while …` the loop would run in a copy of the shell, and `count` would still be 0 here. The same way
you fill an array: `mapfile -t names < <(sort shop.txt)`.

## The other direction: `>( )`

`>( )` is a name to write to. What is written goes into the command. With `tee`, one output can go several ways:

```sh
./backup.sh | tee >(gzip > backup.log.gz) | grep error
```

It's rarely needed, and has a catch: Bash doesn't wait for the command in `>( )` before it goes on. To write to a program and read its
answers, use [`coproc`](/syntax/coproc/).

## Usual mistakes

- **`< (command)`**, with a space between `<` and `(`, gives ``syntax error near unexpected token `('``.
- **`Syntax error: "(" unexpected`**: the script was started with `sh`. Process substitution needs Bash (or Zsh,
  or Ksh).
- **A failure isn't noticed.** The exit status of the command inside is lost, also with `set -e` and `pipefail`.
  When it matters, write to a temporary file from [`mktemp`](/commands/mktemp/) and check.
- **Reading twice.** The output can only be read once, from start to end. Commands that jump around in a file, such
  as `unzip`, or that read it twice, don't work with it.
- **`sudo diff <(…) <(…)`** gives `/dev/fd/63: No such file or directory`: `sudo` closes the connection. Run all of
  it as root: `sudo bash -c 'diff <(…) <(…)'`.
- **`$( )` instead of `<( )`.** `$( )` puts the *text* into the command line; `<( )` a *file name*.
