---
title: sha256sum
description: Calculates a file's checksum, or checks files against a list, to see whether they are intact.
category: Archives and copies
keywords: [checksum, verify download, hash a file, file integrity, compare files, md5sum, sha256, checksum file]
usage: sha256sum [OPTION]... [FILE]...
options:
  - flags: ["-c", "--check"]
    text: Read checksums and names from a list and check those files.
  - flags: ["--quiet"]
    text: When checking, only show the files that don't match.
  - flags: ["--status"]
    text: When checking, print nothing; only the exit status says whether all is well.
  - flags: ["--ignore-missing"]
    text: When checking, skip files in the list that you don't have.
related: [commands/cmp, commands/diff, commands/curl, commands/base64, guides/backups]
exercises: [is-it-intact, intact-or-not, same-content]
setup: |
  printf 'desk lamp 29\noffice chair 89\nstanding desk 199\n' > prices.csv
  printf 'order,total\n1001,29\n1002,199\n' > orders.csv
  touch -d '2025-03-02 09:00' prices.csv orders.csv
---

## The fingerprint of a file

```run
sha256sum prices.csv
```

```output
c8d26ce5b46627d50d59f81efd5740586f6658c064f4cd45013080f524f2d18c  prices.csv
```

The 64 characters are calculated from the contents. The same contents always give the same
checksum; change a single letter and all of it is different. The name and the date don't matter.

## Check a download

Projects publish the checksum next to the file. Let the computer compare: put the published
checksum, **two spaces** and the file name into `sha256sum -c`:

```run
sum=c8d26ce5b46627d50d59f81efd5740586f6658c064f4cd45013080f524f2d18c
echo "$sum  prices.csv" | sha256sum -c
```

```output
prices.csv: OK
```

If the project offers a file such as `SHA256SUMS`, download it into the same folder and run
`sha256sum -c --ignore-missing SHA256SUMS`. [Ubuntu has one](/guides/install-linux/#download-and-check-the-image), for example.

This shows that the file arrived undamaged. It only protects against a manipulated file if the
checksum comes from a place an attacker couldn't change as well.

## Check many files, now and later

Save the checksums of a whole set, for example before copying it to another disk:

```run
sha256sum *.csv > SHA256SUMS
echo '1003,89' >> orders.csv
sha256sum -c SHA256SUMS
```

```output
orders.csv: FAILED
prices.csv: OK
sha256sum: WARNING: 1 computed checksum did NOT match
```

`orders.csv` was changed after the list was made. With `--quiet`, only the problems are shown. The
paths in the list are relative: run the check in the folder where you made it.

## Are two files the same?

On one machine, `cmp` answers that faster. For files on two machines, compare the checksums:

```sh
sha256sum backup.tar.gz
ssh web01 sha256sum backup.tar.gz
```

## In scripts

`sha256sum -c` fails when anything doesn't match, so a script can stop there:

```run
if ! sha256sum -c --status SHA256SUMS; then echo "a file has changed"; fi
```

```output
a file has changed
```

## Usual mistakes

- **"no properly formatted checksum lines found"**: the list isn't in the form `CHECKSUM  NAME`, or
  you gave the file itself to `-c` instead of the list.
- **`echo text | sha256sum`** includes the newline that `echo` adds. Other tools then get a different
  result. Use `printf '%s' text | sha256sum`.
- **Using it for passwords.** Plain checksums of passwords can be guessed quickly. Applications need a
  function made for passwords, such as bcrypt or Argon2.
- **`md5sum` and `sha1sum`** work the same way. They still find transfer errors, but can be tricked on
  purpose, so don't use them for security.
- **macOS** has `shasum -a 256` instead; newer versions also have `sha256sum`.
