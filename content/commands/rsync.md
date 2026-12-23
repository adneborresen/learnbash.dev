---
title: rsync
description: Copies folders, on this machine or to another one, and transfers only what has changed.
category: Archives and copies
keywords: [sync folders, copy to server, mirror directory, backup, incremental copy, copy only changed files, resume copy, sync two folders, "some files/attrs were not transferred", "rsync error code 23"]
usage: rsync [OPTION]... SOURCE... DESTINATION
options:
  - flags: ["-a", "--archive"]
    text: Copy folders completely and keep permissions, times, links and, as root, owners.
  - flags: ["-v", "--verbose"]
    text: List the files that are copied.
  - flags: ["-n", "--dry-run"]
    text: Only show what would happen, without changing anything.
  - flags: ["--delete"]
    text: Delete files in the destination that no longer exist in the source.
  - flags: ["--exclude"]
    arg: PATTERN
    text: Leave out files and folders whose name matches, such as '*.log' or node_modules.
  - flags: ["--exclude-from"]
    arg: FILE
    text: Read the patterns to leave out from this file, one per line.
  - flags: ["-z", "--compress"]
    text: Compress the data on its way, for slow connections.
  - flags: ["-h", "--human-readable"]
    text: Show sizes in units such as K, M and G.
  - flags: ["-P"]
    text: Show the progress of each file and keep partly copied files, so that a broken copy can go on.
  - flags: ["--progress"]
    text: Show the progress of each file.
  - flags: ["--bwlimit"]
    arg: RATE
    text: Use at most this much of the connection, such as 5M for 5 MiB per second.
  - flags: ["-i", "--itemize-changes"]
    text: Show for each file what is different about it.
  - flags: ["-u", "--update"]
    text: Skip files that are newer in the destination.
  - flags: ["-c", "--checksum"]
    text: Compare the contents instead of size and date, which takes much longer.
  - flags: ["-r", "--recursive"]
    text: Copy folders with their contents, but without keeping times and permissions.
  - flags: ["-e", "--rsh"]
    arg: COMMAND
    text: Connect with this command, such as 'ssh -p 2222' for another port.
related: [commands/cp, commands/scp, commands/tar, commands/ssh, guides/backups, guides/share-folders]
exercises: [an-exact-copy, copy-across]
setup: |
  mkdir -p site/images
  echo '<h1>Shop</h1>' > site/index.html
  echo 'h1 { color: navy }' > site/main.css
  echo 'logo' > site/images/logo.svg
  touch -d '2025-03-02 09:00' site/index.html site/main.css site/images/logo.svg site/images site
---

## Copy a folder

```run
rsync -av site/ backup/
```

```output
sending incremental file list
created directory backup
./
index.html
main.css
images/
images/logo.svg

sent …
total size is 38  speedup is …
```

`-a` copies everything inside and keeps dates, permissions and links; `-v` lists the files. Run it
again and nothing is copied: `rsync` compares size and date, and only transfers what differs. If a
large copy breaks off, start the same command again and it continues with the rest.

## The slash at the end matters

`site/` means "what is in site". `site` means the folder itself:

```run
rsync -a site other
ls other backup
```

```output
backup:
images  index.html  main.css

other:
site
```

A slash after the destination makes no difference. Choose one form for the source and stay with it;
the usual accident is a second copy one folder too deep.

## Make an exact copy

Normally files that you deleted stay in the copy. `--delete` removes them there too. It deletes, so
look first with `-n` (dry run):

```run
rm site/main.css
rsync -avn --delete site/ backup/
```

```output
sending incremental file list
deleting main.css
./

sent …
total size is 19  speedup is … (DRY RUN)
```

If that's right, run it without the `n`:

```run
rsync -a --delete site/ backup/
ls backup
```

```output
images  index.html
```

With source and destination swapped, or with an empty source, `--delete` destroys the good copy. The dry
run shows that too: look for lines that begin with `deleting`. Files that `--exclude` leaves out aren't
deleted either.

## To another machine

Put the machine's name and a colon in front of the path. `rsync` connects with SSH and must be
installed on both sides:

```sh
rsync -avz site/ ada@web01:/srv/www/site/     # upload
rsync -avz ada@web01:/srv/www/site/ site/     # download
```

A path without a leading slash, such as `ada@web01:site/`, starts in Ada's home folder. For large
files add `-P`: it shows the progress and can continue a broken transfer.

## Leave files out

```run
echo 'started' > site/debug.log
rsync -avn --exclude='*.log' --exclude='images/' site/ fresh/
```

```output
sending incremental file list
created directory fresh
./
index.html

sent …
total size is 14  speedup is … (DRY RUN)
```

Patterns are compared with the paths inside the source. `images/` leaves out every folder of that
name; `/images/`, with a slash in front, only the one at the top.

## Usual mistakes

- **`skipping directory site`**: `-a` (or `-r`) is missing.
- **`web01` without the colon.** `rsync -a site/ web01` makes a local folder called `web01`.
- **Everything is copied every time.** Without `-a` the dates aren't kept, so the files look changed.
- **Using it as the only backup.** With `--delete`, a file you removed by mistake disappears from the
  copy the next night. Keep several dated copies.
