---
id: log-rotation-broke
title: No new log lines
kind: fix
level: Hard
topics: [processes, files]
check: state
edit: [bin/rotate-logs]
---

## Task

The orders service notes every order in `/var/log/shop/orders.log`. A colleague writes:

> The log was getting too long, so I wrote `~/bin/rotate-logs`, which starts a new one every
> midnight. It ran last night for the first time. Since then `orders.log` has been empty, not one
> line! But the service is running, and the orders do arrive: I see them in the shop.

Repair it. In the end:

- new orders appear in `/var/log/shop/orders.log` again, one line every two seconds or so,
- they still do after `~/bin/rotate-logs` has run the next time, without anybody helping,
- the script still puts the lines from before into `orders.log.1`,
- the orders service is running.

`~/bin/orders` itself is fine. Without arguments it says what it can do.

## Hint 1

The service does write its lines somewhere. Look at the sizes and times of all files in
`/var/log/shop`, twice, a few seconds apart. Then find out which file the service has open.

## Hint 2

A process that has opened a file keeps that file, even when it gets another name. So after the
renaming, the service has to open its log again: `~/bin/orders` has a command for that. It's needed once
now, and in `~/bin/rotate-logs` every night. Where in that script?

## Explanation

```sh
ls -l /var/log/shop                   # orders.log: 0 bytes. orders.log.1: large, and a moment old
lsof /var/log/shop/orders.log*        # orders … 1w … /var/log/shop/orders.log.1
```

The service writes to yesterday's file. It opened `orders.log` when it started, and an open file isn't
tied to its name: `mv` changed the name in the folder, and the service went on writing to the same
file. `touch` then made a new, empty file with the old name, which nobody has open.

So the service must open its log again, after the renaming:

```sh
~/bin/orders reopen                                    # now
echo "$HOME/bin/orders reopen" >> ~/bin/rotate-logs  # and every night, as the last line
```

`orders reopen` sends the process the signal `HUP`, and the service reacts to it by closing the log and
opening `orders.log` anew. Most services on real servers can do this, nginx for example with
`nginx -s reopen`.

There are two more ways:

- **Restart the service** in the script. That always works, but for a moment nobody takes orders.
- **Copy and empty** instead of renaming: `cp orders.log orders.log.1`, then `: > orders.log`. The file stays
  the same, so the service doesn't need to know. Lines that arrive between the two commands are lost,
  and it only works if the service opened the log for appending (`>>`), as this one does.

Usual mistakes:

- **Only repairing today.** `orders reopen` by hand helps until midnight.
- **`orders reopen` before `mv`.** The service then opens the old file once more, and the next line renames
  it.

Nobody has to write such a script. On most servers **logrotate** does this job. Its settings know both
ways: `postrotate` for a command that is run after the renaming, and `copytruncate` for copying and
emptying.
