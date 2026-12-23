---
title: time
description: Runs a command and shows how long it took.
category: Shell built-ins
keywords: [measure time, how long does it take, stopwatch, benchmark, duration, slow script, performance]
usage: time [-p] COMMAND [ARGUMENT]...
options:
  - flags: ["-p"]
    text: Show plain seconds, in the format that every system uses.
related: [commands/date, syntax/debugging, commands/timeout, guides/server-is-slow, howto/tell-me-when-it-is-done]
exercises: []
setup: |
  seq 1 30000 > numbers.txt
---

## How long does it take?

```run
time sleep 2
```

```output

real	0m2.…s
user	0m0.…s
sys	0m0.…s
```

| Line | Meaning |
|---|---|
| `real` | what a clock on the wall would show |
| `user` | time the processor spent on the program itself |
| `sys` | time the processor spent on work for it in the system, such as reading files |

`sleep` only waits, so nearly all of its time is in `real`. When `real` is much longer than the other two
together, the program was waiting for the disk, the network or its turn. When `user` is long, it calculates a
lot. With several processors at work, `user` can be longer than `real`.

## A pipeline or several commands

`time` belongs to Bash's language, so it measures the whole pipeline:

```run
time sort numbers.txt | tail -n 1
```

```output
9999

real	0m…s
user	0m…s
sys	0m…s
```

For several commands, put them in braces:

```run
time { sort numbers.txt > sorted.txt; wc -l sorted.txt; }
```

```output
30000 sorted.txt

real	0m…s
user	0m…s
sys	0m…s
```

A script works like any other command: `time ./export.sh`.

## Only one number

The variable `TIMEFORMAT` says what is printed. `%R` is the `real` time in seconds:

```run
TIMEFORMAT='took %R seconds'
time sleep 1
unset TIMEFORMAT
```

```output
took 1.… seconds
```

In a script, `SECONDS` is often enough. Bash counts it up from the start; set it to 0 to begin again:

```run
SECONDS=0; sleep 2; echo "after about $SECONDS seconds"
```

```output
after about … seconds
```

## Compare fairly

The second run is often faster, because the files are still in memory. Measure several times and compare the
later runs. This machine runs inside your browser, so its times are longer than those of a real server.

## Usual mistakes

- **`time cmd > times.txt` doesn't save the times.** They're printed by the shell on the error output, not by
  the command. Write `{ time cmd; } 2> times.txt`.
- **`time cmd1 && cmd2`** only measures `cmd1`. Use braces.
- **`sudo time cmd` or `/usr/bin/time cmd` looks different.** That's a separate program with the same name.
  On Linux, its `-v` option also shows the memory used.
