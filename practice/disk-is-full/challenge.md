---
id: disk-is-full
title: No space left
kind: fix
level: Medium
topics: [disk, search]
check: state
---

## Task

The shop's data has a small disk of its own, at `/srv/shop`. A colleague writes:

> No orders since eight o'clock! The orders service has stopped, and `~/bin/orders start` only gives
> me an error. I've looked through `/srv/shop`, but there is hardly anything in it. The orders and
> the pictures together aren't even half a MB, and we need every one of them.

Repair it. In the end:

- the orders service runs: `~/bin/orders status` says so,
- at least 1 MB of `/srv/shop` is free while it runs,
- no order and no picture is missing.

`~/bin/orders` itself needs no change.

## Hint 1

Start the service and read the message. Then compare two numbers: how much of `/srv/shop` is used,
and how large are the files that a plain `ls` shows you there? If they don't match, something isn't
being shown.

## Hint 2

`du -sh /srv/shop/*` misses the same thing as `ls`: `*` doesn't stand for names that start with a
dot. Give `du` the folder itself: `du -ah /srv/shop | sort -rh | head`. Before you delete something,
look at what it is and when it was last used. Then start the service.

## Explanation

```sh
~/bin/orders start                              # No space left on device
df -h /srv/shop                                 # 1.8M  1.8M  0  100%
du -sh /srv/shop/*                              # orders and pictures: not even half a MB together
du -ah /srv/shop | sort -rh | head -n 5         # 1.4M  /srv/shop/.import/debug.log
```

**`df`** asks the file system how full it is. **`du`** adds up the files it finds. When `df` says far
more than `du`, look at what `du` was given: the shell leaves names that start with a dot out of
`*`. `du -ah /srv/shop` starts from the folder itself and finds everything below it.

Then look before you delete. The file is a log full of `DEBUG` lines, and `ls -l` shows that
nothing has been written to it since October. Somebody was looking for a mistake in an import, and
forgot to clean up.

```sh
rm /srv/shop/.import/debug.log
~/bin/orders start
```

The second line matters: a service that gave up doesn't come back by itself when there is room again.

Not sure whether anybody still needs the log? Pack it into another place first:
`gzip -c debug.log > ~/debug.log.gz`. Packing it where it lies fails, because the packed copy needs
room on the same full disk before the original can go.

A usual mistake is to delete the largest thing that is **visible**, here a few pictures. That may even
be enough to start the service, and next week the disk is full again. `find /srv/shop -size +1M` is
another quick way to the real one.
