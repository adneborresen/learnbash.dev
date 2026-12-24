---
title: "Is a directory"
description: You gave a folder to a command that works on files. Name a file inside it, or use the option for whole folders.
category: Files and permissions
keywords: ["cannot remove: Is a directory", "cp: -r not specified; omitting directory", "is a directory (not copied)", "read error: Is a directory", EISDIR, "grep: Is a directory", "delete a folder", "copy a folder"]
related: [commands/rm, commands/cp, commands/ls, errors/not-a-directory, errors/directory-not-empty]
exercises: [make-room, search-every-folder]
setup: |
  mkdir -p logs/2025 backup
  printf '09:12 ERROR card refused\n' > logs/shop.log
  printf 'done\n' > logs/2025/old.log
---

## What it means

"Directory" is another word for folder.

```run
cat logs
```

```output
cat: logs: Is a directory
```

`cat` reads files, and `logs` is a folder. Look inside and name the file you want:

```run
ls logs
cat logs/shop.log
```

```output
2025  shop.log
09:12 ERROR card refused
```

## Search a folder

`grep` needs `-r` to go through all files of a folder:

```run
grep ERROR logs
grep -r ERROR logs
```

```output
grep: logs: Is a directory
logs/shop.log:09:12 ERROR card refused
```

With `grep ERROR *`, the message appears for every folder that `*` matches. The files are searched all
the same. `grep -s` hides such messages.

## Copy a folder

`cp` says it in other words, and copies nothing:

```run
cp logs backup
```

```output
cp: -r not specified; omitting directory 'logs'
```

Older versions say only `omitting directory 'logs'`, a Mac `logs is a directory (not copied)`.

`-r` copies the folder with everything in it. `-a` also keeps the dates and permissions, which is what
you want for a backup:

```run
cp -a logs backup
ls backup/logs
```

```output
2025  shop.log
```

## Delete a folder

```run
rm logs/2025
```

```output
rm: cannot remove 'logs/2025': Is a directory
```

`rmdir` deletes a folder only if it's empty, so it can't do much harm. `rm -r` deletes it with
everything inside, and there is no way back. Look first:

```run
find logs/2025
rm -r logs/2025
```

```output
logs/2025
logs/2025/old.log
```

`rm -ri` asks before each file.

## Writing with >

```run
echo 'checked' > logs
```

```output
-bash: logs: Is a directory
```

After `>` comes a file. Add its name: `> logs/checked.txt`. In a script, this happens when a variable is
empty: `> "logs/$name"` becomes `> "logs/"`. Check it with `echo "$name"`.

## Running a folder

```run
./logs
```

```output
-bash: ./logs: Is a directory
```

To go into a folder, use `cd logs`. In a script, look for a line that begins with a path or a variable
such as `$HOME`: Bash tries to run it as a command. Often `cd` or `ls` is missing in front of it.

## Usual mistakes

- **A folder where a file should be.** `mkdir -p config/shop.conf` creates a folder of that name. Remove
  it with `rmdir config/shop.conf`. With Docker, mounting a file that doesn't exist (`-v`) also creates
  such a folder.
- **`rm -rf` out of habit.** `-f` also silences the questions and messages that would have warned you.
  `-r` alone is enough for your own files.
