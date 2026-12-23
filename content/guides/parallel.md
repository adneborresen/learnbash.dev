---
title: Do several things at once
description: "Run commands in parallel in Bash: background jobs and wait, a limit with xargs -P, collecting failures, and when it doesn't help."
category: Write better scripts
keywords: [run in parallel, background jobs, multiple processes, xargs -P, gnu parallel, concurrency, speed up script, wait for all, limit number of jobs, parallel loop, loop in parallel]
related: [syntax/background, commands/wait, commands/xargs, commands/flock, guides/processes-and-signals]
exercises: [in-the-background, wait-for-it, one-at-a-time]
setup: |
  cat > check-shop.sh <<'EOF'
  #!/bin/bash
  # check-shop.sh NAME SECONDS: pretends to ask a shop how it is
  sleep "$2"
  if [[ $1 == oslo ]]; then
    echo "$1: no answer" >&2
    exit 1
  fi
  echo "$1: fine"
  EOF
  mkdir -p logs
  for i in 1 2 3 4; do seq 2000 > "logs/day$i.log"; done
---

A script does one thing after another. If each thing mostly waits, for a server or a disk, the time
adds up for nothing. Ten checks of two seconds take twenty seconds in a row, and two seconds side by
side.

The examples use `check-shop.sh`, which waits for some seconds and then says that a shop is fine.

## Start in the background, then wait

`&` at the end of a line starts the command and goes on at once. `wait` waits until all of them have
finished.

```run
cat > check-all.sh <<'END'
#!/usr/bin/env bash
bash check-shop.sh bergen 3 &
bash check-shop.sh malmo 1 &
wait
echo "all checked"
END
bash check-all.sh
```

```output
malmo: fine
bergen: fine
all checked
```

The answers come in the order in which they're ready. If you forget `wait`, the script says "all
checked" at once, although nothing has been.

A loop does the same for a list:

```sh
for shop in "${shops[@]}"; do
  bash check-shop.sh "$shop" 1 &
done
wait
```

## Notice failures

`wait` without a number always succeeds, even if a job failed. To know, remember the process number
of each job, which is in `$!`, and wait for them one by one:

```run
cat > check-all.sh <<'END'
#!/usr/bin/env bash
pids=()
bash check-shop.sh bergen 1 & pids+=($!)
bash check-shop.sh oslo 2 & pids+=($!)
bash check-shop.sh malmo 3 & pids+=($!)

failed=0
for pid in "${pids[@]}"; do
  wait "$pid" || failed=$(( failed + 1 ))
done
echo "$failed of ${#pids[@]} failed"
(( failed == 0 ))
END
bash check-all.sh
```

```output
bergen: fine
oslo: no answer
malmo: fine
1 of 3 failed
```

`wait PID` has the exit status of that job, also if the job has ended long before. The last line
gives the script a status that says whether all went well.

`set -e` doesn't notice failures in the background. You have to look yourself.

## Not all at once: xargs -P

With three jobs, start them all. With three hundred, the machine slows down or the server blocks
you. You want a limit, and `xargs -P` has one:

```run
printf '%s\n' bergen malmo turku aarhus |
  xargs -P 2 -I{} bash check-shop.sh {} 1 | sort
```

```output
aarhus: fine
bergen: fine
malmo: fine
turku: fine
```

`-P 2` keeps two running at any moment: when one ends, the next starts. `-I{}` puts each line in the
place of `{}`, one line for each command.

For files, let `find` deliver the names, with zero bytes so that spaces do no harm. `-n 1` gives
each command one file:

```run
find logs -name '*.log' -print0 | xargs -0 -P 4 -n 1 gzip
ls logs
```

```output
day1.log.gz  day2.log.gz  day3.log.gz  day4.log.gz
```

If any of the commands fails, `xargs` ends with status 123. So this is also the shortest way to
notice failures.

For more than one command per item, put them into a small script or an exported function, or give
them to `bash -c`:

```run
printf '%s\n' bergen malmo |
  xargs -P 2 -I{} bash -c 'echo "asking $1"; sleep 1' _ {} | sort
```

```output
asking bergen
asking malmo
```

The name arrives as `$1`. Don't write `{}` inside the quotes: a name with a quote or a `;` in it
would become part of the program.

## A limit in Bash

`wait -n` waits until any one job ends. With it, a loop can keep the number of running jobs below a
limit:

```run
cat > limited.sh <<'END'
#!/usr/bin/env bash
max=2
for shop in bergen malmo turku; do
  while (( $(jobs -rp | wc -l) >= max )); do wait -n; done
  echo "asking $shop"
  bash check-shop.sh "$shop" 2 > /dev/null &
done
wait
END
bash limited.sh
```

```output
asking bergen
asking malmo
asking turku
```

The third line comes two seconds after the others. `jobs -rp` prints the process numbers of the
running jobs. This needs Bash 4.3 or later.

## How many?

If the commands calculate (compress, convert images), use as many as the machine has processors.
`nproc` prints that number: `xargs -P "$(nproc)"`. More only makes them wait for each other.

If they wait for the network, more is possible, but be polite: a few connections to somebody else's
server, not fifty.

If they all read and write the same slow disk, running them at once can even take longer.

## Keep the output apart

All jobs write to the same screen. Short lines usually arrive whole, longer output gets mixed. Give
each job a file of its own, and put them together at the end:

```run
cat > check-all.sh <<'END'
#!/usr/bin/env bash
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
for shop in malmo bergen turku; do
  bash check-shop.sh "$shop" 1 > "$out/$shop" 2>&1 &
done
wait
cat "$out"/*
END
bash check-all.sh
```

```output
bergen: fine
malmo: fine
turku: fine
```

Now the order is always the same too.

Never let several jobs change the same file. Two that read a number, add one and write it back will
lose one of the two. If they must share a file, let them take turns with
[`flock`](/commands/flock/).

## Variables don't come back

A job in the background is a copy of the shell. What it changes in a variable stays in the copy:

```run
total=0
{ total=5; } &
wait
echo "$total"
```

```output
...
0
```

Return results through a file or through the exit status.

## Stop them all

When a script is stopped, its background jobs go on, also after Ctrl+C: Bash starts them in a way
that ignores it. One line near the beginning ends them together with the script:

```sh
trap 'kill $(jobs -p) 2> /dev/null' EXIT
```

Give each job a time limit as well, because one that hangs would keep `wait` waiting for ever:
`timeout 30 bash check-shop.sh "$shop" 1 &`.

## GNU parallel

[GNU parallel](https://www.gnu.org/software/parallel/) is a program for exactly this. It isn't
installed by default, and it isn't on this machine. It keeps the output of the jobs apart, shows the
progress, tries again after a failure, and can use several computers:

```sh
parallel -j 4 bash check-shop.sh {} 1 ::: bergen malmo turku
```

When `xargs -P` isn't enough any more, look at it before you write your own.

## Before you start

Measure first: `time ./script.sh`. If the script spends its time starting ten thousand small
programs in a loop, one `awk` for the whole file makes it faster than any number of parallel jobs.
