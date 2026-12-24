---
title: cd
description: Changes the folder you are working in.
category: Files and folders
keywords: [change directory, change folder, go to folder, go back, parent folder, home folder, chdir, change directory in a script, cd in a script doesn't work]
usage: cd [-L|-P] [DIR]
options:
  - flags: ["-P"]
    text: Go to the real folder when the path contains a symbolic link, so that pwd shows the real path.
  - flags: ["-L"]
    text: Keep symbolic links in the path as you typed them. This is how cd works without options.
related: [commands/pwd, commands/ls, commands/pushd, errors/no-such-file-or-directory, errors/not-a-directory]
exercises: [find-your-desk, back-on-track]
setup: |
  mkdir -p warehouse/orders/2025 warehouse/returns 'warehouse/spare parts'
  printf 'lamp 4\n' > warehouse/orders/open.txt
---

## Go into a folder

Every shell has a current folder, and names you type are looked up there. `cd` changes it. It prints
nothing when it worked; the prompt shows the new folder, and so does `pwd`.

```run
cd warehouse/orders
pwd
```

```output
/home/learner/warehouse/orders
```

A path that starts with `/` or `~` works from anywhere. Any other path starts at the current folder.

## Go up, home and back

| Type | To go to |
|---|---|
| `cd ..` | the folder above |
| `cd ../..` | two folders up |
| `cd` | your home folder |
| `cd ~/warehouse` | a folder inside your home folder |
| `cd /var/log` | exactly this folder |
| `cd -` | the folder you were in before |

```run
cd ~/warehouse/orders
cd ../returns
pwd
```

```output
/home/learner/warehouse/returns
```

`cd -` also prints where it takes you. Repeat it to switch between two folders:

```run
cd -
cd -
```

```output
/home/learner/warehouse/orders
/home/learner/warehouse/returns
```

## Names with spaces

Quote the name, or press Tab after its first letters and let Bash complete it.

```run
cd ~/warehouse/spare parts
cd ~/warehouse/"spare parts"
pwd
```

```output
-bash: cd: too many arguments
/home/learner/warehouse/spare parts
```

The `~` has to stay outside the quotes: inside them, it is an ordinary character.

## In scripts

A script that goes on after a failed `cd` works in the wrong folder, and may delete the wrong files.
Stop when `cd` fails:

```sh
cd /srv/shop/cache || exit 1
rm -- *.tmp
```

A script has its own current folder. When it ends, you are still where you started it. To change
folder for only one or two commands, use parentheses: `(cd warehouse && ls)`.

## Usual mistakes

```run
cd ~
cd Warehouse
cd /warehouse
cd warehouse/orders/open.txt
```

```output
-bash: cd: Warehouse: No such file or directory
-bash: cd: /warehouse: No such file or directory
-bash: cd: warehouse/orders/open.txt: Not a directory
```

- **Capitals count.** `Warehouse` and `warehouse` are different names on Linux.
- **A slash in front changes the meaning.** `/warehouse` is a folder at the very top of the system,
  not in the current folder.
- **`cd` only goes to folders.** To see a file, use `less open.txt`, or `cd` to the folder it is in.
- **`cd..` without a space** is not a command. Write `cd ..`.
- **`cd "$dir"` with an empty variable** does nothing and still reports success, so `|| exit` doesn't help. In a script, write
  `cd "${dir:?}" || exit 1`: that stops with a message if `dir` is empty. Only Bash 5.3 and later complain by themselves
  (`cd: null directory`).
- **`Permission denied`** means that you may not enter the folder: it needs the `x` permission.
