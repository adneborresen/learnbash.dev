---
id: deleted-but-full
title: Full without files
kind: fix
level: Hard
topics: [disk, processes]
check: state
---

## Task

The shop's disk, `/srv/shop`, is nearly full. A colleague writes:

> Yesterday I looked for the largest file there, an old log, and deleted it. But the monitoring still
> complains: `df` says more than 80% used. I've counted twice, and all files together aren't even
> 300 KB. Is the disk broken?

The disk is fine, and it really is nearly full. Get the space back. In the end:

- less than half of `/srv/shop` is used,
- all three services of the shop run: `~/bin/shopctl status` lists them,
- the files in `/srv/shop/data` are unchanged.

`~/bin/shopctl` itself needs no change. Without arguments it says what it can do.

## Hint 1

`rm` only takes away a file's name. When is the space given back? Not as long as the file is still
in use. So look for processes that have files open on that disk.

## Hint 2

`lsof +L1` lists open files that have no name any more (fewer than 1 link). It shows which process has
one, and how large it is. Close it by restarting the service the process belongs to.

## Explanation

```sh
df -h /srv/shop          # 4.0M  3.3M  700K  83%
du -sh /srv/shop         # not even 200K
lsof +L1                 # shopctl 450 … 1w … 3400034 0 … /srv/shop/log/mailer.log (deleted)
```

`df` asks the file system, `du` adds up the files it can find by name. When `df` says much more, and
no hidden file explains it, the rest often belongs to files without a name.

A name in a folder is only a **link** to the file. `rm` removes that link. The file itself, with its
space, is freed when there is no link left **and** no process has it open. The mailer opened its log
when it started and has kept it open since then. After the `rm`, it went on writing, into a file that
nobody can see.

`lsof +L1` lists open files with fewer than one link. The column `SIZE/OFF` shows the size and `NAME`
the old name, with `(deleted)` after it. Restarting the service closes the file:

```sh
~/bin/shopctl restart mailer
```

The space is back at once, and the mailer starts a new log.

- **When a service can't be restarted right now**, the file can be emptied through the process. `1` is
  the number before the `w` in the column `FD`:

  ```sh
  : > /proc/PID/fd/1
  ```

  The space is free, but the process still writes to a file without a name, so the restart is only
  postponed.
- **Killing the process is half a repair.** The space comes back, and no mail goes out until somebody
  starts the mailer again.
- **To free the space of a log that is in use, empty it instead of deleting it:** `: > mailer.log`. The
  file stays the same, and the process goes on writing to it.

Without `sudo`, `lsof` only sees the files of your own processes. On a server, use `sudo lsof +L1`.
