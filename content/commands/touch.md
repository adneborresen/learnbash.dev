---
title: touch
description: Creates empty files, and changes the date of files that already exist.
category: Files and folders
keywords: [create empty file, new file, make a file, change file date, modification time, timestamp, create file, create a file, create a new file, create file from terminal, make a new file]
usage: touch [OPTION]... FILE...
options:
  - flags: ["-c", "--no-create"]
    text: Change the date of existing files only; don't create any.
  - flags: ["-d", "--date"]
    arg: DATE
    text: Set this date instead of now, such as '2025-06-01 17:05' or 'yesterday 12:00'.
  - flags: ["-r", "--reference"]
    arg: FILE
    text: Set the same dates as this file has.
  - flags: ["-m"]
    text: Change only the date of the last change (modification time).
  - flags: ["-a"]
    text: Change only the date of the last reading (access time).
  - flags: ["-t"]
    arg: STAMP
    text: Set this date, written as digits, such as 202506011705.
  - flags: ["-h", "--no-dereference"]
    text: Change the date of a symbolic link itself, not of the file it points to.
related: [commands/stat, commands/ls, commands/mkdir, commands/nano, commands/find]
exercises: []
setup: |
  printf 'port=80\n' > shop.conf
  printf 'lamp,49\n' > prices.csv
  touch -d '2025-03-04 09:30' shop.conf prices.csv
---

## Create an empty file

```run
touch todo.txt notes.txt
ls
```

```output
notes.txt  prices.csv  shop.conf  todo.txt
```

Existing files keep their contents. `touch` only changes their date, so it's safe to run twice:

```run
touch shop.conf
cat shop.conf
```

```output
port=80
```

To create a file with something in it, use an editor, or save a command's output:
`echo "port=80" > shop.conf`. Unlike `touch`, `>` empties a file that already exists.

## Set a date

Every file has the date of its last change, the one `ls -l` shows. `touch` sets it to now, or with `-d` to
any date:

```run
touch -d '2025-06-01 17:05' notes.txt
ls -l notes.txt
```

```output
-rw-r--r-- 1 learner learner 0 Jun  1  2025 notes.txt
```

`-d` also understands words such as `yesterday 12:00`, `2 hours ago` or `last friday`. This helps when
you test something that depends on a file's age, such as a script that deletes old files. The `touch` of macOS
doesn't know such words, only complete dates.

`-r` copies the date of another file:

```run
touch -r prices.csv todo.txt
ls -l --time-style=long-iso prices.csv todo.txt
```

```output
-rw-r--r-- 1 learner learner 8 2025-03-04 09:30 prices.csv
-rw-r--r-- 1 learner learner 0 2025-03-04 09:30 todo.txt
```

## Remember when something happened

An empty file can serve as a mark in time. `find` can then list what changed after it:

```run
touch -d '2025-05-01' last-check
find . -name '*.txt' -newer last-check
```

```output
./notes.txt
```

## Usual mistakes

- **`touch reports/june.txt` fails with `No such file or directory`.** `touch` creates files, not folders.
  Create the folder first: `mkdir -p reports`.
- **`touch june report.txt` creates two files.** Quote a name with spaces: `touch "june report.txt"`.
- **A mistyped name creates a new file** instead of changing the date of the old one. `-c` prevents that.
- **`Permission denied`.** To create a file you need write permission in the folder. To set a date other
  than now, you must own the file.
