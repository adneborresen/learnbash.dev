---
title: How do I find out what uses the memory?
description: "List the processes that use the most memory, add them up per program, and see whether Linux had to kill one because it ran out."
category: Programs and the machine
keywords: [high memory usage, ram usage by process, which process uses most memory, ps sort by memory, top memory, memory leak, out of memory, oom killer, rss vs vsz, pss, smem]
related: [commands/free, commands/ps, howto/add-swap, errors/killed, guides/server-is-slow]
exercises: [who-is-hungry]
setup: |
  allow_sudo
  useradd -r shop
  mkfifo -m 600 /srv/orders.pipe    # both wait here for orders, and none come
  chown shop /srv/orders.pipe
  cat > /usr/local/bin/shopdb <<'EOF'
  #!/bin/bash
  tables=$(printf '%*s' 7000000 '')
  read -r order <> /srv/orders.pipe
  EOF
  cat > /usr/local/bin/shop-web <<'EOF'
  #!/bin/bash
  # Reads the catalogue, then starts three more processes that share it
  catalogue=$(printf '%*s' 3000000 '')
  for n in 1 2 3; do (read -r order <> /srv/orders.pipe) & done
  read -r order <> /srv/orders.pipe
  EOF
  chmod 755 /usr/local/bin/shopdb /usr/local/bin/shop-web
  su -s /bin/bash -c 'PATH=/usr/local/bin:$PATH
    shopdb > /dev/null 2>&1 < /dev/null &
    shop-web > /dev/null 2>&1 < /dev/null &' shop
  sleep 3
---

```run
ps -eo pid,user,rss,%mem,comm --sort=-rss | head -n 6
```

```output
  PID USER       RSS %MEM COMMAND
… shop … shopdb
… shop … shop-web
...
```

The process with the most memory comes first. `rss` is the memory it has right now, in kilobytes, and `%mem` the same in
per cent of all memory. In [`top`](/commands/top/), the key `M` sorts like this, and keeps the list up to date.

## Is there a problem at all?

```run
free -h
```

```output
               total        used        free      shared  buff/cache   available
Mem: …
Swap: …
```

Only the last column, **available**, answers that: so much is left for programs. A small number under `free` is normal,
because Linux keeps files in memory as long as nobody else needs the space.

## Add up all processes of a program

Web servers and browsers consist of many processes. Each one looks harmless:

```run
ps -eo rss=,comm= | awk '{ sum[$2] += $1; n[$2]++ }
  END { for (c in sum) printf "%6.1f MB in %d: %s\n", sum[c]/1024, n[c], c }' |
  sort -rn | head -n 2
```

```output
 … MB in 4: shop-web
 … MB in 1: shopdb
```

Now `shop-web` is first. But this sum is too high. Memory that several processes share counts in full for each of them.
The kernel also knows each one's fair share, `Pss`: there, memory that four processes share counts as a quarter for each.

```run
for pid in $(pgrep -x shop-web); do
  sudo grep -E '^(Rss|Pss):' "/proc/$pid/smaps_rollup" | xargs
done
```

```output
Rss: … kB Pss: … kB
Rss: … kB Pss: … kB
Rss: … kB Pss: … kB
Rss: … kB Pss: … kB
```

On this machine, `Rss` is about 4 MB for each of the four, and `Pss` about 1 MB. Only the numbers after `Pss` can be added
up. The program `smem` does that for all processes, if you install it: `sudo smem -t -k`. (On Debian and Ubuntu, take
`sudo apt install --no-install-recommends smem`. Otherwise a whole library for charts comes with it.)

On a server with systemd, `systemctl status nginx` shows the memory of a whole service, and `systemd-cgtop -m` compares all
of them. For containers it's `docker stats`.

## Did a program die of it?

When nothing is left, Linux kills a process to save the rest, often the largest. The program can't write that into its
log, but the kernel does:

```sh
sudo dmesg -T | grep -i 'killed process'
```

```
[Wed Dec 23 12:38:17 2026] Out of memory: Killed process 10182 (python3) total-vm:1258880kB, anon-rss:1237248kB, …
```

What to do then is on the page about [`Killed`](/errors/killed/).

## Does it grow?

One number doesn't show a leak. Write down one per minute, inside [`tmux`](/commands/tmux/), and look at the file the next
day. 2071 is the number of the process, from the column `PID`:

```sh
while sleep 60; do
  echo "$(date '+%F %T') $(ps -o rss= -p 2071)"
done >> memory.log
```

A program that takes more and more for hours, and never gives any back, probably has a fault. Until it's repaired,
restart it now and then.

## Usual mistakes

- **Reading `VSZ`**, the other number in `ps aux`. It counts everything the program has reserved, also what it never used.
  It's often many times too large.
- **The sum is much smaller than what's used.** Files in `/dev/shm` or a `/tmp` that lives in memory belong to no process.
  `df -h -t tmpfs` shows them.
- **`ps: illegal option`** on a Mac: its `ps` has no `--sort`. `ps -axm -o pid,rss,comm | head` does the same.
- **Cleaning up with `drop_caches`.** That throws away the files kept in memory, which would have been given up anyway, and
  makes everything slower for a while.
