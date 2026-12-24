---
title: "Pipe: `|`"
description: Sends the output of one command to the next command as its input.
category: Input and output
keywords: [pipe symbol, pipeline, vertical bar, chain commands, combine commands]
related: [commands/grep]
exercises: [count-the-lines, how-many-errors, top-visitor]
setup: |
  printf '%s\n' pear apple fig apple pear apple > fruit.txt
---

## Connect two commands

A pipe takes what the command on its left prints and gives it to the command on its right to read.

```run
sort fruit.txt | uniq -c
```

```output
      3 apple
      1 fig
      2 pear
```

If you can't find `|` on your keyboard, see [how to type it](/howto/type-special-characters/).

`sort` prints the lines in order. They don't appear on the screen: `uniq -c` reads them and counts
repeated lines. No file in between is needed, and you can go on:

```run
sort fruit.txt | uniq -c | sort -rn | head -n 1
```

```output
      3 apple
```

All commands of a pipeline run at the same time. Each starts working on the first lines while the
command before it is still producing more.

## Error messages don't go through the pipe

Only the normal output does. Error messages still appear on the screen:

```run
cat fruit.txt missing.txt | wc -l
```

```output
cat: missing.txt: No such file or directory
6
```

To send error messages through the pipe too, write `2>&1 |`, or `|&` in Bash.

## Did it work?

A pipeline's exit status is that of its **last** command, so a failure earlier on is easy to miss.
In the example above `cat` failed, but `wc` succeeded:

```run
cat missing.txt 2> /dev/null | wc -l; echo "exit status: $?"
```

```output
0
exit status: 0
```

In a script, `set -o pipefail` makes the whole pipeline fail when any part of it does.

## Usual mistakes

- **A command that doesn't read its input.** `ls | rm` does nothing useful: `rm` wants names as
  arguments, not as input. Turn input into arguments with `xargs`.
- **Changing a variable at the end of a pipe.** Each part of a pipeline runs in its own copy of the
  shell, so a variable set in `... | while read -r line; do count=...; done` is lost afterwards.
  Write `while read -r line; do ...; done < file` instead.
- **Sorting a file into itself.** `sort f | cat > f` can empty the file: the shell opens (and empties)
  `f` before `sort` has read it. Write to a new file, or use `sort -o f f`.
