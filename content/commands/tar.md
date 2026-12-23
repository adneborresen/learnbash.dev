---
title: tar
description: Packs a folder into one archive file such as backup.tar.gz, and unpacks it again.
category: Archives and copies
keywords: [extract tar.gz, unpack archive, compress folder, create archive, tgz, untar, "tar xzf", backup folder, "Removing leading / from member names", file changed as we read it]
usage: tar [OPTION]... -f ARCHIVE [FILE]...
options:
  - flags: ["-c", "--create"]
    text: Create a new archive.
  - flags: ["-x", "--extract"]
    text: Unpack an archive.
  - flags: ["-t", "--list"]
    text: List what is in an archive without unpacking it.
  - flags: ["-f", "--file"]
    arg: ARCHIVE
    text: Use this archive file; its name must follow directly after the f.
  - flags: ["-z", "--gzip"]
    text: Compress or uncompress with gzip (.tar.gz, .tgz).
  - flags: ["-J", "--xz"]
    text: Compress or uncompress with xz (.tar.xz), which is smaller but slower.
  - flags: ["-j", "--bzip2"]
    text: Compress or uncompress with bzip2 (.tar.bz2).
  - flags: ["--zstd"]
    text: Compress or uncompress with zstd (.tar.zst), which is fast.
  - flags: ["-a", "--auto-compress"]
    text: Choose the compression from the end of the archive's name.
  - flags: ["-v", "--verbose"]
    text: Show each file name; when listing, also show permissions, size and date.
  - flags: ["-C", "--directory"]
    arg: FOLDER
    text: Go to this folder first, to unpack there or to pack files from there.
  - flags: ["--exclude"]
    arg: PATTERN
    text: Leave out files whose name matches, such as '*.log'. Put it before the folder to pack.
  - flags: ["--strip-components"]
    arg: NUMBER
    text: When unpacking, remove this many folders from the start of each name.
  - flags: ["-k", "--keep-old-files"]
    text: Do not replace files that already exist when unpacking; report them as errors.
  - flags: ["-p", "--preserve-permissions"]
    text: Restore the exact permissions from the archive when unpacking.
  - flags: ["-O", "--to-stdout"]
    text: Print the unpacked files instead of writing them to disk.
  - flags: ["-r", "--append"]
    text: Add files to the end of an archive that isn't compressed.
  - flags: ["-T", "--files-from"]
    arg: FILE
    text: Read the names of the files to pack from this file, one per line.
  - flags: ["-h", "--dereference"]
    text: Pack the files that symbolic links point to instead of the links.
  - flags: ["--wildcards"]
    text: When unpacking or listing, allow patterns such as '*.jpg' in the names.
related: [commands/gzip, commands/zip, commands/rsync, commands/sha256sum, guides/backups, guides/build-from-source]
exercises: [pack-it-up, look-before-you-unpack, one-file-from-the-archive, pack-without-cache]
setup: |
  mkdir -p site/images
  echo '<h1>Shop</h1>' > site/index.html
  echo 'logo' > site/images/logo.svg
  echo 'started' > site/debug.log
  touch -d '2025-03-02 09:00' site/index.html site/images/logo.svg site/debug.log
  touch -d '2025-03-02 09:00' site/images site
---

## Pack a folder

**c**reate, compress with g**z**ip, into this **f**ile. The archive's name comes first, then what to
pack:

```run
tar -czf site.tar.gz site
ls
```

```output
site  site.tar.gz
```

`tar` prints nothing when all went well. The folder itself stays as it is.

## Look inside

Look before you unpack somebody else's archive:

```run
tar -tf site.tar.gz
```

```output
site/
site/debug.log
site/index.html
site/images/
site/images/logo.svg
```

Everything is inside one folder, `site`, so unpacking adds only that folder. If the names have no
common folder, all files would land among your own. `tar -tvf` also shows sizes and dates.

## Unpack

```run
mkdir restore
tar -xf site.tar.gz -C restore
ls restore
```

```output
site
```

`-C` says where to unpack; without it, the files go into the current folder. `tar` recognises the
compression itself when it reads an archive, so `-xf` works for `.tar.gz`, `.tar.xz` and others.

**Files with the same names are replaced without a question.** Unpack into a new, empty folder and
compare, or use `-k` to keep what exists.

## Only one file

Give its name exactly as `-t` shows it:

```run
tar -xf site.tar.gz -C restore site/index.html
tar -xOf site.tar.gz site/index.html
```

```output
<h1>Shop</h1>
```

`-O` prints the file instead of writing it to disk. For a pattern, add `--wildcards`:
`tar -xf site.tar.gz --wildcards '*.svg'`.

## Leave files out

`--exclude` goes before the folder. Quote the pattern, or the shell replaces it first:

```run
tar -czf clean.tar.gz --exclude='*.log' site
tar -tf clean.tar.gz
```

```output
site/
site/index.html
site/images/
site/images/logo.svg
```

## Which paths end up in the archive

The names are stored as you typed them. To pack a folder from elsewhere without its long path, go
there with `-C`:

```run
tar -czf images.tar.gz -C site images
tar -tf images.tar.gz
```

```output
images/
images/logo.svg
```

With a full path, `tar` removes the first `/` and says so
(``Removing leading `/' from member names``). That's harmless: it only makes sure that
unpacking can't overwrite `/etc`.

## Usual mistakes

- **The archive's name is missing.** `tar -czf *.csv` takes the first of your files as the archive and
  overwrites it.
- **Something stands between the `f` and the name.** `tar -cfz site.tar.gz site` creates an archive called
  `z`: the `f` must be last.
- **"Cowardly refusing to create an empty archive"**: you said where to write but not what to pack.
- **"Not found in archive"**: the name must match completely, folders included. Copy it from the list.
- **"This does not look like a tar archive"**: look at it with `head -n 5 NAME`. A download is often
  an error page.
- **"xz: Cannot exec" or "xz: not found"**: the program for that compression isn't installed. The package
  is called `xz-utils` on Debian and Ubuntu, `xz` elsewhere.
- **Packing files while they change** gives "file changed as we read it". For a database, make an
  export first and pack that.
- On macOS, `tar` is a different program (bsdtar), but nearly all options on this page work there too.
