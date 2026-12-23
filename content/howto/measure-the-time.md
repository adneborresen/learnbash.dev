---
title: How do I measure how long a script takes?
description: Time a command with time or a part of a script with SECONDS, print it as hours and minutes, and find the slow line of a script.
category: Inside a script
keywords: [execution time, elapsed time, stopwatch, time a script, how long did it take, benchmark, milliseconds, SECONDS, slow script, runtime]
related: [commands/time, commands/date, syntax/debugging, guides/dates-and-times, howto/write-a-log, howto/tell-me-when-it-is-done]
exercises: []
setup: |
  cat > import.sh <<'EOS'
  #!/bin/bash
  sleep 0.2
  sleep 1.5
  echo "imported 12 orders"
  EOS
  chmod +x import.sh
---

From outside, put `time` in front:

```run
time ./import.sh
```

```output
imported 12 orders

real	0m…s
user	0m…s
sys	0m…s
```

`real` is the time that passed. `user` and `sys` are the time the processor worked on it. If they are much
smaller than `real`, the script mostly waited, for a disk, a server or a `sleep`.

Inside a script, use `SECONDS`. Bash counts it up by itself:

```run
SECONDS=0
./import.sh
echo "The import took $SECONDS seconds."
```

```output
imported 12 orders
The import took … seconds.
```

At the start of a script it's 0 anyway, so `$SECONDS` at the end is the time of the whole script. It counts whole
seconds, and can be one too high or too low.

## As hours and minutes

```run
seconds=4985
printf '%d:%02d:%02d\n' \
  $(( seconds / 3600 )) $(( seconds % 3600 / 60 )) $(( seconds % 60 ))
```

```output
1:23:05
```

## Always report the time

This line at the top of a script says how long it took, also after an error:

```sh
trap 'echo "status $? after $SECONDS seconds" >&2' EXIT
```

## Milliseconds

Since version 5, Bash has the exact time in `EPOCHREALTIME`, with six digits after the point. Without the point,
it's a whole number of microseconds, with which Bash can calculate:

```run
start=${EPOCHREALTIME/[.,]/}
sleep 0.3
end=${EPOCHREALTIME/[.,]/}
echo "$(( (end - start) / 1000 )) ms"
```

```output
… ms
```

In older versions, GNU `date` does the same: `start=$(date +%s%3N)`. The `date` of a Mac may not know `%N`.

## Which line is slow?

`bash -x` prints each command before it runs. `PS4` is the text in front of it, and can contain the time:

```run
PS4='+ $SECONDS s: ' bash -x ./import.sh
```

```output
+ … s: sleep 0.2
+ … s: sleep 1.5
+ … s: echo 'imported 12 orders'
imported 12 orders
```

Look for the place where the number jumps: the line **before** the jump took the time. With `$EPOCHREALTIME` in
`PS4` you see the fractions too. As root, Bash ignores a `PS4` from outside: set it in the script, before a line
with `set -x`.

## Usual mistakes

- **`time ./import.sh > times.txt`** saves the output of the script, not the times. They're printed by the
  shell, on the error output. Write `{ time ./import.sh; } 2> times.txt`.
- **Measuring once.** The second run is often faster, because the files are still in memory. Run it several
  times.
- **`SECONDS` in brackets or in a pipe** is the count of a copy of the shell. Setting it to 0 there changes
  nothing outside.
