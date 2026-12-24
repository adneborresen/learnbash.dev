---
title: zip
description: Packs files into a .zip archive, which unzip unpacks and Windows and macOS open directly.
category: Archives and copies
keywords: [create zip file, unzip, extract zip, compress folder, zip a folder, windows archive, unzip one file]
usage: zip [OPTION]... ARCHIVE.zip FILE...
options:
  - flags: ["-r", "--recurse-paths"]
    text: Pack folders with everything in them.
  - flags: ["-x", "--exclude"]
    arg: PATTERN
    text: Leave out files whose name matches, such as '*.log'.
  - flags: ["-e", "--encrypt"]
    text: Ask for a password and encrypt the contents, with weak encryption.
  - flags: ["-j", "--junk-paths"]
    text: Store only the file names, without their folders.
  - flags: ["-u", "--update"]
    text: Replace files that have become newer and add new ones.
  - flags: ["-d", "--delete"]
    text: Remove files from the archive.
  - flags: ["-FS", "--filesync"]
    text: Bring an existing archive up to date, and remove files from it that are gone from the folder.
  - flags: ["-y", "--symlinks"]
    text: Store symbolic links as links instead of the files they point to.
  - flags: ["-q", "--quiet"]
    text: Do not list each file while packing.
  - flags: ["-9", "--compress-9"]
    text: Compress as well as possible, which takes longer.
related: [commands/tar, commands/gzip, commands/base64, commands/sha256sum]
exercises: []
setup: |
  base64 -d > photos.zip <<'ZIPDATA'
  UEsDBBQAAAAAAABIYloAAAAAAAAAAAAAAAAHAAAAcGhvdG9zL1BLAwQUAAAAAAAASGJaAfudXRYAAAAWAAAADwAAAHBob3Rv
  cy9sYW1wLnR4dGRlc2sgbGFtcCwgZnJvbnQgdmlldwpQSwMEFAAAAAAAAEhiWisj3cQZAAAAGQAAAA8AAABwaG90b3MvZGVz
  ay50eHRzdGFuZGluZyBkZXNrLCBzaWRlIHZpZXcKUEsBAhQDFAAAAAAAAEhiWgAAAAAAAAAAAAAAAAcAAAAAAAAAAAAQAO1B
  AAAAAHBob3Rvcy9QSwECFAMUAAAAAAAASGJaAfudXRYAAAAWAAAADwAAAAAAAAAAAAAApIElAAAAcGhvdG9zL2xhbXAudHh0
  UEsBAhQDFAAAAAAAAEhiWisj3cQZAAAAGQAAAA8AAAAAAAAAAAAAAKSBaAAAAHBob3Rvcy9kZXNrLnR4dFBLBQYAAAAAAwAD
  AK8AAACuAAAAAAA=
  ZIPDATA
---

## Pack a folder

`-r` includes everything in the folder. The archive's name comes first:

```sh
zip -r photos.zip photos
```

```
  adding: photos/ (stored 0%)
  adding: photos/lamp.jpg (stored 0%)
  adding: photos/desk.jpg (stored 0%)
```

Without `-r` the archive contains an empty folder. `zip` isn't on this practice machine, so you can't
run this one here; `unzip` is.

If `photos.zip` exists already, `zip` **adds to it** and replaces files with the same name. Files
that you deleted from the folder stay in the archive. For a fresh one, remove the old one first, or use
`zip -FS -r photos.zip photos`.

## Look inside

```run
unzip -l photos.zip
```

```output
Archive:  photos.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
        0  03-02-2025 09:00   photos/
       22  03-02-2025 09:00   photos/lamp.txt
       25  03-02-2025 09:00   photos/desk.txt
 --------                     -------
       47                     3 files
```

Check whether everything is inside one folder. If not, unpack it into a new folder, or the files end
up among your own. Other versions of `unzip` show the date as `2025-03-02`.

## Unpack

`-d` names the folder to unpack into. `unzip` creates it if needed:

```run
unzip photos.zip -d restore
find restore -type f | sort
```

```output
Archive:  photos.zip
   creating: photos/
  inflating: photos/lamp.txt
  inflating: photos/desk.txt
restore/photos/desk.txt
restore/photos/lamp.txt
```

When a file exists already, `unzip` asks. `-n` never replaces files, `-o` always does; one of the two
is needed in scripts, which can't answer.

To see one file without unpacking, use `-p`:

```run
unzip -p photos.zip photos/desk.txt
```

```output
standing desk, side view
```

## Leave files out

Patterns after `-x` match the names as they are in the archive. Quote them:

```sh
zip -r site.zip site -x '*.log' 'site/node_modules/*'
```

## zip or tar?

| | `zip` | `tar -czf` |
|---|---|---|
| Opens on Windows without extra programs | yes | in recent versions |
| Keeps Linux owners and permissions | permissions | both; owners when unpacked as root |
| Take out one file quickly | yes | reads the whole archive |
| Usual on servers | for exchange with others | for backups and software |

## Usual mistakes

- **"name not matched" and "Nothing to do!"**: the archive goes first, then the files. `zip` takes
  the first name as the archive and adds `.zip` to it if needed.
- **`gunzip photos.zip` or `tar -xf photos.zip`.** They are different formats; use `unzip`.
- **`unzip *.zip` says "filename not matched".** `unzip` takes only the first name as an archive and
  looks for the others inside it. Use a loop: `for f in *.zip; do unzip -n "$f"; done`.
- **Trusting `zip -e` with secrets.** Its old encryption can be broken, and the file names stay
  readable. `gpg -c` or 7-Zip encrypt properly.
