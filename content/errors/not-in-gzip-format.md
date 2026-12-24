---
title: "gzip: stdin: not in gzip format"
description: The file is called .gz, but something else is in it, often an error page from a download. Look at its first bytes.
category: Files and permissions
keywords: ["tar: Child returned status 1", "tar: Error is not recoverable: exiting now", "gzip: not in gzip format", "gunzip not in gzip format", "tar.gz won't extract", "This does not look like a tar archive", "corrupt archive download", "curl tar.gz not in gzip format", "End-of-central-directory signature not found"]
related: [commands/tar, commands/gzip, commands/curl, howto/unpack-any-archive, commands/sha256sum]
exercises: [pack-it-up, look-before-you-unpack, is-it-intact]
setup: |
  mkdir -p /srv/www photos
  printf 'lamp\n' > photos/lamp.jpg
  tar -czf /srv/www/photos-2026.tar.gz photos
  tar -cf stock.tar.gz photos
  rm -r photos
  start_web_server /srv/www 8080
---

## What it means

`tar -xz` asks `gzip` to unpack the file first. `gzip` looks at the first two bytes, and they aren't those of a
gzip file. The name doesn't matter, only the contents:

```run
curl -sS -O http://localhost:8080/photos.tar.gz
tar -xzf photos.tar.gz
```

```output

gzip: stdin: not in gzip format
tar: Child returned status 1
tar: Error is not recoverable: exiting now
```

The first line is the reason. The two from `tar` only say that its helper failed.

## Look inside

```run
ls -l photos.tar.gz
head -c 60 photos.tar.gz
```

```output
-rw-r--r-- 1 learner learner 124 … photos.tar.gz
<HTML><HEAD><TITLE>404 Not Found</TITLE></HEAD>
<BODY><H1>40…
```

124 bytes are far too few for a folder of photos. And it's a web page: the server didn't have the file, so it sent an error
page, and `curl` saved that under the name of the archive.

If you see unreadable characters instead, look at the first bytes with `xxd`, or let `file` name the format, if it's
installed:

```run
head -c 6 photos.tar.gz | xxd
```

```output
00000000: 3c48 544d 4c3e                           <HTML>
```

| First bytes | Text | What it is | Unpack it with |
|---|---|---|---|
| `1f8b` | | gzip | `tar -xf`, or `gunzip` if it isn't a `.tar` |
| `3c` | `<` | A web page | Not an archive. Download it again |
| `504b` | `PK` | zip | `unzip` |
| `fd37 7a58 5a` | `.7zXZ` | xz | `tar -xf`, or `unxz` |
| `425a 68` | `BZh` | bzip2 | `tar -xf`, or `bunzip2` |
| `28b5 2ffd` | | zstd | `tar -xf`, or `unzstd` |

## Download it again

The address was wrong. Here the file has the year in its name. With `-f`, `curl` says so instead of saving an error
page, and with `-L` it follows when a server says that the file has moved:

```run
curl -fsSLO http://localhost:8080/photos.tar.gz
curl -fsSLO http://localhost:8080/photos-2026.tar.gz
tar -xzf photos-2026.tar.gz
ls photos
```

```output
curl: (22) The requested URL returned error: 404
lamp.jpg
```

Use `-fL` for every download in a script. A page where you have to log in or to accept something is also saved as a web page.
There, copy the address of the real file from your browser.

If the server publishes a checksum, [`sha256sum -c`](/commands/sha256sum/) shows whether the download is what it should be.

## It's a tar file, but not a compressed one

Somebody forgot the `z` when the archive was made:

```run
tar -xzf stock.tar.gz
tar -xvf stock.tar.gz
```

```output

gzip: stdin: not in gzip format
tar: Child returned status 1
tar: Error is not recoverable: exiting now
photos/
photos/lamp.jpg
```

Leave out the `z` when you unpack. GNU `tar` then finds out by itself whether and how a file is compressed. It can't do
that if the archive comes through a pipe; there you have to say it.

Some browsers, Safari among them, unpack a download without asking and may leave you with a plain `.tar`.

## In a pipe

`curl … | tar -xz` hides what the server sent. Save the file first, or at least add `-f`, so that nothing goes into the
pipe when the server reports an error:

```run
curl -fsSL http://localhost:8080/photos-2026.tar.gz | tar -xzv
```

```output
photos/
photos/lamp.jpg
```

## Usual mistakes

- **Renaming the file to `.tar.gz`.** The name doesn't change what's in it.
- **`unexpected end of file`** is another message: it is gzip, but the end is missing. The download was interrupted.
- **`End-of-central-directory signature not found`** is what `unzip` says in the same situation: the file isn't a zip, or its end is
  missing. Look inside it in the same way.
- **Copying with an old FTP program in text mode**, which changes some of the bytes. Use `scp`, `sftp` or `rsync`.
