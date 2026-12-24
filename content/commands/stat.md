---
title: stat
description: Shows everything the system knows about a file, such as its size, dates, permissions and owner.
category: Files and folders
keywords: [file details, file size in bytes, permissions in numbers, modification time, inode, file metadata, octal permissions, file size]
usage: stat [OPTION]... FILE...
options:
  - flags: ["-c", "--format"]
    arg: FORMAT
    text: Print only what the format asks for, such as '%s %n' for the size and the name.
  - flags: ["--printf"]
    arg: FORMAT
    text: Print like -c, but understand \n and \t and don't start a new line by itself.
  - flags: ["-L", "--dereference"]
    text: Show the file that a symbolic link points to instead of the link.
  - flags: ["-f", "--file-system"]
    text: Show the file system the file is on instead of the file.
  - flags: ["-t", "--terse"]
    text: Print all values on one line, for programs to read.
related: [commands/ls, commands/touch, commands/chmod, commands/date, guides/permissions]
exercises: [rename-photos]
setup: |
  mkdir -p keys
  printf 'sku,price\nlamp,49\nchair,120\n' > prices.csv
  printf 'example\n' > keys/shop.key
  chmod 600 keys/shop.key
  touch -d '2025-06-01 17:05' prices.csv
  touch -d '2025-03-04 09:30' keys/shop.key
  ln -s keys/shop.key key
---

## Show everything about a file

```run
stat prices.csv
```

```output
  File: prices.csv
  Size: 28 …
Device: …
Access: (0644/-rw-r--r--)  Uid: ( 1000/ learner)   Gid: ( 1000/ learner)
Access: …
Modify: 2025-06-01 17:05:00.000000000 +0000
Change: …
 Birth: …
```

`Size` is in bytes. `Access` appears twice: first the permissions, in numbers and in letters, then the
date the file was last read. The four dates are:

| Line | Changes when |
|---|---|
| `Access` | the file is read (often updated only once a day) |
| `Modify` | the contents change; this is the date `ls -l` shows |
| `Change` | the contents, name, owner or permissions change; it can't be set by hand |
| `Birth` | the file is created |

## Only the value you need

`-c` prints a line in the format you give. In scripts this is safer than cutting columns out of `ls -l`:

```run
stat -c '%s' prices.csv
stat -c '%a %U %n' prices.csv keys/shop.key
```

```output
28
644 learner prices.csv
600 learner keys/shop.key
```

| Code | Prints |
|---|---|
| `%n` | the name |
| `%s` | the size in bytes |
| `%a`, `%A` | the permissions as `644`, as `-rw-r--r--` |
| `%U`, `%G` | the owner, the group |
| `%y`, `%Y` | the last change as a date, as seconds since 1970 |
| `%F` | the kind: `regular file`, `directory`, `symbolic link` … |
| `%i`, `%h` | the inode number, the number of hard links |

Seconds are easy to calculate with. This prints how many days lie between two files:

```run
old=$(stat -c %Y keys/shop.key)
new=$(stat -c %Y prices.csv)
echo "$(( (new - old) / 86400 )) days"
```

```output
89 days
```

## Links

For a symbolic link, `stat` describes the link itself. `-L` follows it:

```run
stat -c '%F, %s bytes' key
stat -L -c '%F, %s bytes' key
```

```output
symbolic link, 13 bytes
regular file, 8 bytes
```

## Usual mistakes

- **`stat -c` fails on a Mac.** macOS has a different `stat`, with `-f` for the format: `stat -f %z file`
  prints the size there.
- **The size isn't the space on the disk.** `du` shows what a file really occupies.
- **For a folder, the size says nothing about its contents.** Use `du -sh folder`.
