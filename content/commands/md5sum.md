---
title: md5sum
description: Calculates the MD5 checksum of files, to find equal files or to compare a download with a published MD5 value.
category: Archives and copies
keywords: [md5, md5 checksum, checksum of a file, verify md5, compare files, find duplicates, hash, md5 hash of a string, md5 mac]
usage: md5sum [OPTION]... [FILE]...
options:
  - flags: ["-c", "--check"]
    text: Read checksums and names from a list and check those files.
  - flags: ["--quiet"]
    text: When checking, only show the files that don't match.
  - flags: ["--status"]
    text: When checking, print nothing; only the exit status says whether all is well.
  - flags: ["--ignore-missing"]
    text: When checking, skip files in the list that you don't have.
  - flags: ["--strict"]
    text: When checking, also fail if a line of the list isn't in the right form.
  - flags: ["-w", "--warn"]
    text: When checking, say which lines of the list aren't in the right form.
  - flags: ["--tag"]
    text: Print the name first, in the form that macOS and BSD use.
  - flags: ["-z", "--zero"]
    text: End each line with a zero byte instead of a new line, for programs that read names with special characters.
related: [commands/sha256sum, howto/find-duplicate-files, commands/cmp, commands/uniq]
exercises: [same-content, is-it-intact]
setup: |
  mkdir photos
  printf 'desk lamp, front view\n' > photos/lamp.jpg
  cp photos/lamp.jpg photos/IMG_2041.jpg
  printf 'oak shelf\n' > photos/shelf.jpg
  printf 'label printer driver 1.4\n' > driver.bin
---

## The checksum of a file

```run
md5sum driver.bin
```

```output
01dd694db1f9fb8d8fbf50a05c65ff4d  driver.bin
```

The 32 characters are calculated from the contents. If two files have the same contents, they have the same checksum,
whatever they are called. One other letter, and it looks completely different.

## Is my download complete?

Older download pages often show an MD5 value. Let the computer compare: put the value, **two spaces** and the file name into
`md5sum -c`.

```run
sum=01dd694db1f9fb8d8fbf50a05c65ff4d
echo "$sum  driver.bin" | md5sum -c
```

```output
driver.bin: OK
```

This finds a download that broke off or was damaged on the way. If the page offers a file with checksums, such as `MD5SUMS`,
save it in the same folder and run `md5sum -c --ignore-missing MD5SUMS`.

## Find equal files

Sort the checksums, and equal files stand next to each other. `uniq -w 32` compares only the checksum, and `-D` prints all
lines that repeat:

```run
md5sum photos/* | sort | uniq -w 32 -D
```

```output
c7b8a2839c7dc8766537e5782e7b5e43  photos/IMG_2041.jpg
c7b8a2839c7dc8766537e5782e7b5e43  photos/lamp.jpg
```

For whole folder trees, and for deleting the copies safely, see
[How do I find duplicate files?](/howto/find-duplicate-files/) If you only have two files, `cmp` is faster.

## Not for security

Since 2004 it has been known how to make two different files with the same MD5 checksum, and today it takes seconds. So a
matching MD5 value is no proof that nobody has **changed** a file on purpose. It's still good at finding accidents.

| What for | Use |
|---|---|
| Your own lists, new scripts | [`sha256sum`](/commands/sha256sum/) |
| A page that only shows an MD5 value | `md5sum`, to find transfer errors |
| Equal files in your own folders | either; `sha256sum` is a safe habit |
| Passwords | neither: a function made for passwords, such as bcrypt |

`sha256sum` takes the same options, so changing over means typing another name. The page about it also shows how to keep and
check a list for many files.

## Usual mistakes

- **`echo shop | md5sum` differs from what a website calculates.** `echo` adds a new line, and it's counted. Use
  `printf '%s' shop | md5sum`.
- **The name is in the way.** For the bare value: `md5sum driver.bin | cut -d ' ' -f 1`.
- **`no properly formatted checksum lines found`.** `-c` wants the list, not the file itself. The same message appears if the list
  contains only names or only checksums, or longer checksums, such as those of `sha256sum`.
- **`FAILED open or read`.** The name in the list isn't in this folder. Go to the folder where the list was made.
- **`md5sum: command not found`** on an older Mac: the command there is `md5`, and `md5 -r` prints nearly the same form.
