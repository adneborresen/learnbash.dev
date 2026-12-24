---
title: pwd
description: Prints the full path of the folder you are in.
category: Files and folders
keywords: [where am i, current folder, current directory, print working directory, full path]
usage: pwd [-L|-P]
options:
  - flags: ["-P"]
    text: Print the real path, with symbolic links replaced by the folders they point to.
  - flags: ["-L"]
    text: Print the path as you reached it, including symbolic links. This is how pwd works without options.
related: [commands/cd, commands/ls, commands/realpath]
exercises: [look-around]
setup: |
  mkdir -p releases/v42/config
  ln -s releases/v42 current
---

## Where am I?

`pwd` stands for "print working directory", the folder that commands use when you don't name another
one.

```run
cd releases/v42
pwd
```

```output
/home/learner/releases/v42
```

The path starts with `/`, the top of the system, and names every folder on the way. The prompt shows
the same place in short: `~` stands for your home folder, here `/home/learner`.

Check with `pwd` before a command that deletes or moves files by a pattern such as `*`.

## Real path or link

If you went through a symbolic link, `pwd` shows the path you took. `-P` shows where you really are:

```run
cd ~/current
pwd
pwd -P
```

```output
/home/learner/current
/home/learner/releases/v42
```

The difference matters with `cd ..`: it goes back along the path you took, here to your home folder and
not to `releases`.

## In scripts

Bash keeps the same path in the variable `PWD`, so a script doesn't need to run `pwd` to get it:

```run
echo "Working in $PWD"
```

```output
Working in /home/learner/current
```

That is the folder the script was **started from**, not the folder the script is in. To find the
second, a script can use this line:

```sh
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
```

## Usual mistakes

- **`pwd file.txt` doesn't show the path of a file.** Bash's `pwd` ignores what you write after it.
  Use `realpath file.txt`.
- **A variable called `PWD`.** Bash sets it at every `cd`. Pick another name for your own variables,
  and write them in lower case.
