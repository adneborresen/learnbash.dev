---
title: pv
description: "Shows how much data has gone through a pipe, how fast, and how long it will still take, and can limit the speed."
category: Working with text
keywords: [progress bar, pipe viewer, progress of a copy, how long will it take, database import progress, tar progress, gzip progress, limit speed, throttle, bandwidth limit, eta]
usage: pv [OPTION]... [FILE]...
options:
  - flags: ["-s", "--size"]
    arg: SIZE
    text: "Say how much data will come, such as 500M or 2G, so that pv can show a percentage and the time left."
  - flags: ["-L", "--rate-limit"]
    arg: RATE
    text: "Let through at most this much per second, such as 500K or 5M."
  - flags: ["-l", "--line-mode"]
    text: Count lines instead of bytes.
  - flags: ["-N", "--name"]
    arg: NAME
    text: Write this name in front of the display.
  - flags: ["-q", "--quiet"]
    text: Show nothing, for example if you only want to limit the speed with -L.
  - flags: ["-W", "--wait"]
    text: Show nothing until the first data arrives, for example while a program still asks for a password.
  - flags: ["-n", "--numeric"]
    text: Print only the percentage as a number, on a new line each time.
  - flags: ["-f", "--force"]
    text: Show the progress even if the error output isn't a terminal.
  - flags: ["-d", "--watchfd"]
    arg: PID
    text: Show how far a program that is already running has read or written its files.
related: [howto/show-progress, commands/dd, commands/tar, commands/gzip, syntax/pipe]
exercises: []
---

`pv` passes on what it reads, unchanged, and shows meanwhile how far it is. It has to be installed on nearly every system
(`sudo apt install pv`) and isn't on this practice machine. The output here comes from an Ubuntu.

## Import a database and see how long it takes

```sh
pv shop.sql.gz | gunzip | psql -q shop
```

```
40.0MiB 0:00:02 [20.0MiB/s] [=============>               ]  49% ETA 0:00:02
```

`pv FILE` takes the place of `cat FILE`. From left to right, you see how much has gone through, the time since the start, the current speed, a
bar, the percentage, and how long it will still take (*ETA*).

`pv` knows the size of a file, so put it at the beginning, where the file is read. The percentage then is that of the packed file, which is just as good. For MySQL and
MariaDB, the end is `| mysql shop`.

The display goes to the error output. So the data in the pipe isn't affected, and you can write the result into a file with `>`.

## In the middle of a pipe

```sh
tar -cf - shop | pv | gzip > shop.tar.gz
```

```
 160MiB 0:00:04 [40.6MiB/s] [   <=>                                         ]
```

Here `pv` can't know how much will come. It shows that something is moving, but no percentage. Tell it the size with `-s`:

```sh
tar -cf - shop | pv -s "$(du -sb shop | cut -f 1)" | gzip > shop.tar.gz
```

```
 159MiB 0:00:04 [40.3MiB/s] [============>                ]  46% ETA 0:00:04
```

`du -sb` gives the size of the folder in bytes. The archive is a little larger, so the end can take a moment longer than announced.

## Unpack, compress, write an image

```sh
pv shop.tar.gz | tar -xzf -                     # unpack
pv access.log | gzip > access.log.gz            # compress
pv shop.sql.gz | ssh web02 'cat > shop.sql.gz'  # copy to another machine
zcat shop.sql.gz | pv -l | wc -l                # count lines instead of bytes
```

To write an image to a USB stick, first find the right name with `lsblk`. Everything on that disk is replaced:

```sh
lsblk
pv debian.iso | sudo dd of=/dev/sdX bs=4M iflag=fullblock conv=fsync
```

[`dd`](/commands/dd/) can also do it alone, with `status=progress`. It shows no percentage. At the end, both seem to stand still for a while: the
data is still on its way to the stick.

## Slow it down

`-L` limits the speed, so that a copy doesn't take up the whole connection or keep the disk busy:

```sh
pv -L 5M shop.sql.gz | ssh web02 'cat > shop.sql.gz'
```

```
20.0MiB 0:00:04 [5.03MiB/s] [=====>                       ]  24% ETA 0:00:13
```

`5M` means 5 MiB per second. Don't write `5MB`. `rsync --bwlimit=5M` and `scp -l` have limits of their own.

## It's already running

You've started a large `cp` and would like to know how far it is. `-d` looks at a running program:

```sh
sudo pv -d "$(pgrep -x -n cp)"
```

It shows a line for each file that the program has open, and ends with it. This works only on Linux.

## Usual mistakes

- **Only the last command counts.** If `gunzip` fails in the middle, the pipe can still look successful. In a script, write
  [`set -o pipefail`](/syntax/pipe/) first.
- **No display in a script or in cron.** `pv` shows nothing if the error output isn't a terminal. That's what you want in a log. `-f` forces it.
- **`cat file | pv`** loses the size and with it the percentage. Write `pv file`.
- **`pv big.iso` alone** writes the data on the screen. It needs a pipe, or `> copy.iso`.
- **It's fast and then stands still.** The first megabytes only fill the memory in between. Trust the time left after a few seconds.
- **`sudo pv FILE > /etc/…`** fails, because the shell opens the target, without `sudo`. Use `pv FILE | sudo tee /etc/… > /dev/null`.
