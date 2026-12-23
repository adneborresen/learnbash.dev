---
title: "missing operand"
description: The command needs a file name or another argument that isn't there. Often a variable was empty or a search found nothing.
category: Running commands
keywords: ["missing file operand", "missing destination file operand after", "cp: missing", "rm: missing operand", "too few arguments", "not enough arguments", "the following required arguments were not provided"]
related: [commands/cp, commands/xargs, syntax/default-values, errors/unbound-variable]
exercises: [make-a-backup, a-name-that-isnt-set]
setup: |
  mkdir -p logs
  printf 'started\n' > logs/shop.log
  printf 'lamp,2\n' > orders.csv
---

## What it means

An operand is what a command works on, such as a file or a folder. These commands got too few of them:

```run
mkdir
cp orders.csv
```

```output
mkdir: missing operand
Try 'mkdir --help' for more information.
cp: missing destination file operand after 'orders.csv'
Try 'cp --help' for more information.
```

In Ubuntu 26.04, `mkdir` and some others say
`error: the following required arguments were not provided:` instead ([why](/guides/ubuntu-26-04/)).

The second message shows how far `cp` got: it has `orders.csv`, but doesn't know where to copy it. Name
the place as well. (`.` is the current folder, `..` the one above it.)

```run
cp orders.csv logs/
ls logs
```

```output
orders.csv  shop.log
```

On a Mac, most commands show only how they are used, for example `usage: mkdir [-pv] …`.

With `chmod`, the permissions come first. If only a file name is there, `chmod` takes it for them:

```run
chmod orders.csv
```

```output
chmod: missing operand after ‘orders.csv’
Try 'chmod --help' for more information.
```

## You did give it a name: an empty variable

If the command looks complete, look at its variables. An unquoted variable without a value disappears,
as if it weren't there:

```run
echo "backup folder: '$backup_dir'"
cp orders.csv $backup_dir
```

```output
backup folder: ''
cp: missing destination file operand after 'orders.csv'
Try 'cp --help' for more information.
```

Check the spelling and whether the variable was set in this shell or script. With quotes, the message is
clearer, because `cp` sees an empty name:

```run
cp orders.csv "$backup_dir"
```

```output
cp: cannot create regular file '': No such file or directory
```

In a script, stop before the command when a value is missing. `${name:?message}` does that:

```run
cat > save.sh <<'END'
#!/bin/bash
target=${1:?usage: save.sh FOLDER}
cp orders.csv "$target"
END
bash save.sh
```

```output
save.sh: line 2: 1: usage: save.sh FOLDER
```

## A search found nothing

On Linux, `xargs` runs its command once even when no names arrive:

```run
find logs -name '*.tmp' | xargs rm
```

```output
rm: missing operand
Try 'rm --help' for more information.
```

Nothing is wrong here: there are no such files. `xargs -r` runs the command only when there is something
to do:

```run
find logs -name '*.tmp' | xargs -r rm
```

Without `xargs`, `find logs -name '*.tmp' -delete` has the same effect. It also copes with spaces in the
names, on which `xargs` alone would split them.

## Usual mistakes

- **Names sent through a pipe.** `ls | rm` gives `rm` nothing: it wants names as arguments, not as
  input.
- **A name that starts with `#`.** In `mkdir #archive`, everything from `#` on is a comment. Write
  `mkdir '#archive'`.
- **A line break in the middle of a command.** In a script, a long command that goes on in the next line
  needs a `\` as the very last character of the line, without a space after it.
