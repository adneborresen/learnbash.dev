---
title: mkdir
description: Creates new folders, one or several at a time.
category: Files and folders
keywords: [create folder, make directory, new folder, create directory, nested folders, create directory if not exists, make parent directories]
usage: mkdir [OPTION]... DIRECTORY...
options:
  - flags: ["-p", "--parents"]
    text: Create missing folders on the way too, and don't complain if the folder already exists.
  - flags: ["-m", "--mode"]
    arg: MODE
    text: Give the new folder these permissions, such as 700 for only you.
  - flags: ["-v", "--verbose"]
    text: Print a line for each folder that is created.
related: [commands/rmdir, commands/cd, commands/ls, syntax/brace-expansion, errors/file-exists]
exercises: [make-room, make-a-set, safe-to-repeat, folders-for-the-year]
setup: |
  mkdir orders
  printf 'lamp 4\n' > prices
---

## Create a folder

```run
mkdir invoices
ls
```

```output
invoices  orders  prices
```

`mkdir` prints nothing when it worked. Give several names to create several folders:
`mkdir invoices returns`.

## Create a folder inside a folder that doesn't exist yet

`mkdir` creates only the last folder of a path, and fails if one before it is missing. `-p` creates
all of them. `-v` shows what is created:

```run
mkdir -pv reports/2025/june
```

```output
mkdir: created directory 'reports'
mkdir: created directory 'reports/2025'
mkdir: created directory 'reports/2025/june'
```

With `-p`, a folder that already exists is not an error. In a script that runs more than once, that is
what you want:

```run
mkdir -p reports/2025/june; echo "exit status: $?"
```

```output
exit status: 0
```

## Create a whole set

Bash expands braces into several names before `mkdir` starts:

```run
mkdir -p photos/{lamps,chairs}/{small,large}
ls photos photos/lamps
```

```output
photos:
chairs  lamps

photos/lamps:
large  small
```

`{01..12}` makes twelve names from `01` to `12`, for example `mkdir {01..12}`. Don't quote the braces,
and don't put spaces in them.

## A folder only you can open

`-m` sets the permissions at once, so there is no moment when others can look inside:

```run
mkdir -m 700 private
ls -ld private
```

```output
drwx------ 2 learner learner … private
```

`-m` applies to the last folder only. Folders that `-p` creates on the way get the usual permissions.

## Usual mistakes

- **`cannot create directory ‘orders’: File exists`.** Something with this name is already there. It
  may be a file: a folder can't have the same name as a file next to it. Look with `ls -ld orders`.
- **`cannot create directory ‘a/b’: No such file or directory`.** The folder `a` is missing. Use `-p`,
  or check the spelling: with `-p`, a typing mistake creates a second folder instead of an error.
- **`mkdir new customers` creates two folders**, `new` and `customers`. Quote a name with spaces:
  `mkdir "new customers"`. In a script, `new-customers` is easier to work with.
- **`Permission denied`.** You need write permission in the folder that will contain the new one.
